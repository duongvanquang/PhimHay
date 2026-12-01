'use strict';
// Cloud Functions của PhimHay: bán "Gỡ quảng cáo" bằng chuyển khoản VietQR + SePay,
// và thông báo "Phim mới đang chiếu rạp" hằng tuần (weeklyNewReleases).
// Thiết kế: docs/superpowers/specs/2026-11-30-vietqr-bank-transfer-design.md
// Cài đặt: docs/bank_transfer_setup.md
const crypto = require('node:crypto');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { setGlobalOptions, logger } = require('firebase-functions/v2');
const { onCall, onRequest, HttpsError } = require('firebase-functions/v2/https');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const { getMessaging } = require('firebase-admin/messaging');
const { defineSecret } = require('firebase-functions/params');
const bank = require('./bank');
const notify = require('./notify');

initializeApp();
setGlobalOptions({ region: 'asia-southeast1', maxInstances: 10 });
const db = getFirestore();
const sepayKey = defineSecret('SEPAY_API_KEY');
const tmdbKey = defineSecret('TMDB_API_KEY');
const MAX_OPEN_ORDERS = 10;
const REUSE_MARGIN_MS = 5 * 60000;

const hash = (text) => crypto.createHash('sha256').update(text).digest('hex');

function userId(request) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  return request.auth.uid;
}

/** App gọi: tạo (hoặc dùng lại) đơn chuyển khoản, trả thông tin để hiện mã VietQR. */
exports.bankOrderCreate = onCall(async (request) => {
  const uid = userId(request);
  const { BANK_BIN, BANK_ACCOUNT, BANK_NAME, BANK_OWNER } = process.env;
  if (!BANK_BIN || !BANK_ACCOUNT || !BANK_OWNER) {
    throw new HttpsError('failed-precondition', 'bank-not-configured');
  }
  let order;
  try {
    order = bank.createOrder(uid, request.data?.productId, Date.now());
  } catch (e) {
    if (e instanceof bank.BankError) throw new HttpsError('invalid-argument', e.code);
    throw e;
  }
  if ((await db.doc(`premium/${uid}`).get()).exists) {
    throw new HttpsError('already-exists', 'already-premium');
  }
  // Dùng lại đơn của cùng gói: đơn đã chuyển thiếu (để chuyển thêm cho đủ, dù
  // đã quá hạn) hoặc đơn còn hạn. Tránh tạo đơn rác.
  const open = await db
    .collection('orders')
    .where('uid', '==', uid)
    .where('status', 'in', ['pending', 'underpaid'])
    .limit(20)
    .get();
  const mine = open.docs.filter((d) => d.get('productId') === order.productId);
  const same =
    mine.find((d) => d.get('status') === 'underpaid') ??
    mine.find((d) => d.get('expires') > order.time + REUSE_MARGIN_MS);
  if (!same && open.docs.filter((d) => d.get('expires') > order.time).length >= MAX_OPEN_ORDERS) {
    throw new HttpsError('resource-exhausted', 'too-many-orders');
  }
  const code = same?.id ?? bank.makeCode();
  if (!same) await db.doc(`orders/${code}`).create(order);
  const data = same?.data() ?? order;
  return {
    code,
    amount: data.amount,
    paidTotal: data.paidTotal ?? 0,
    expires: data.expires,
    bin: BANK_BIN,
    account: BANK_ACCOUNT,
    bank: BANK_NAME ?? '',
    owner: BANK_OWNER,
  };
});

/** App gọi (nút "Tôi đã chuyển khoản"): trạng thái đơn của chính người dùng. */
exports.bankOrderGet = onCall(async (request) => {
  const uid = userId(request);
  const code = String(request.data?.code ?? '');
  if (bank.findCodes(code)[0] !== code) throw new HttpsError('invalid-argument', 'bad-code');
  const snap = await db.doc(`orders/${code}`).get();
  if (!snap.exists || snap.get('uid') !== uid) throw new HttpsError('not-found', 'no-order');
  return {
    status: snap.get('status'),
    amount: snap.get('amount'),
    paidTotal: snap.get('paidTotal') ?? 0,
  };
});

/** SePay gọi khi tài khoản ngân hàng nhận tiền. */
exports.bankWebhook = onRequest({ secrets: [sepayKey] }, async (request, response) => {
  if (request.method !== 'POST') return response.status(405).send('method');
  if (!bank.sameKey(request.get('authorization'), sepayKey.value())) {
    return response.status(401).send('bad key');
  }
  const { id, transferType, transferAmount, content, accountNumber, referenceCode } =
    request.body ?? {};
  const info = `SePay id=${id} ref=${referenceCode ?? '-'} số tiền=${transferAmount} nội dung="${content}"`;
  // Giao dịch không liên quan vẫn trả thành công để SePay không gửi lại.
  if (id === undefined || transferType !== 'in') {
    return response.status(200).json({ success: true });
  }
  if (String(accountNumber) !== process.env.BANK_ACCOUNT) {
    // Tiền vào nhưng sai số tài khoản: thường do BANK_ACCOUNT trong .env sai định dạng.
    logger.warn(`Tiền vào tài khoản ${accountNumber} khác BANK_ACCOUNT, bỏ qua: ${info}`);
    return response.status(200).json({ success: true });
  }
  try {
    let matched = false;
    for (const code of bank.findCodes(content)) {
      if (await settleOrder(code, String(id), Number(transferAmount), referenceCode)) {
        matched = true;
        break;
      }
    }
    if (!matched) logger.warn(`Tiền vào không khớp đơn nào (cần kiểm tra / hoàn tay): ${info}`);
    return response.status(200).json({ success: true });
  } catch (e) {
    logger.error(e);
    return response.status(500).json({ success: false });
  }
});

/**
 * Trả về true nếu [code] đúng là một đơn. Mỗi giao dịch ngân hàng chỉ xử lý
 * một lần (khóa processed/{sha256}). Đủ tiền thì ghi quyền gỡ quảng cáo vào
 * cùng chỗ với gói mua qua App Store / Google Play (premium/{uid}).
 */
async function settleOrder(code, transactionId, amount, referenceCode) {
  const orderRef = db.doc(`orders/${code}`);
  const lockRef = db.doc(`processed/${hash(`bank:${transactionId}`)}`);
  return db.runTransaction(async (tx) => {
    const [orderSnap, lock] = await Promise.all([tx.get(orderRef), tx.get(lockRef)]);
    if (!orderSnap.exists) return false;
    if (lock.exists) return true;
    const order = orderSnap.data();
    const premiumRef = db.doc(`premium/${order.uid}`);
    const premium = await tx.get(premiumRef);
    const now = Date.now();
    const { status, total, excess } = bank.settle(order, amount, premium.exists);

    tx.create(lockRef, {
      uid: order.uid,
      time: now,
      order: code,
      amount,
      result: status,
      sepayId: transactionId,
      referenceCode: referenceCode ?? null,
    });
    switch (status) {
      case 'paid': {
        const purchaseKey = `bank_${code}`;
        tx.update(orderRef, { status: 'paid', paidTotal: total, paidAt: now });
        tx.create(db.doc(`purchases/${purchaseKey}`), {
          uid: order.uid,
          productId: order.productId,
          platform: 'bank',
          createdAt: FieldValue.serverTimestamp(),
        });
        tx.create(premiumRef, {
          purchaseKey,
          productId: order.productId,
          platform: 'bank',
          grantedAt: FieldValue.serverTimestamp(),
        });
        if (excess > 0) {
          logger.error(`Đơn ${code}: chuyển dư ${excess} (${total}/${order.amount}), cần hoàn tiền`);
        }
        break;
      }
      case 'underpaid':
        logger.error(`Đơn ${code}: thiếu tiền (${total}/${order.amount}), chờ chuyển thêm hoặc hoàn tiền`);
        tx.update(orderRef, { status: 'underpaid', paidTotal: total });
        break;
      case 'duplicate':
        logger.error(`Đơn ${code}: nhận tiền lần hai (${amount}), cần hoàn tiền`);
        break;
      case 'already-premium':
        logger.error(`Đơn ${code}: tài khoản đã gỡ quảng cáo từ trước (${total}), cần hoàn tiền`);
        tx.update(orderRef, { status: 'refund', paidTotal: total });
        break;
    }
    return true;
  });
}

/**
 * Thứ Hai 09:00 (giờ VN): báo tối đa 3 phim mới xuất hiện trong danh sách đang
 * chiếu rạp ở VN (chưa báo) tới chủ đề new_releases; lần chạy đầu chỉ ghi nhớ.
 * Ghi mã đã báo TRƯỚC khi gửi: hàm có chạy lại cũng không gửi trùng (lỡ thiếu
 * một lần còn hơn trùng).
 * Cần gói Blaze + secret TMDB_API_KEY. Hướng dẫn: docs/notifications_setup.md
 */
exports.weeklyNewReleases = onSchedule(
  { schedule: 'every monday 09:00', timeZone: 'Asia/Ho_Chi_Minh', secrets: [tmdbKey] },
  async () => {
    const url = new URL('https://api.themoviedb.org/3/movie/now_playing');
    url.search = new URLSearchParams({
      api_key: tmdbKey.value(),
      region: 'VN',
      language: 'vi-VN',
      page: '1',
    }).toString();
    const response = await fetch(url);
    if (!response.ok) {
      logger.error('TMDB now_playing lỗi', { status: response.status });
      return;
    }
    const { results } = await response.json();
    const ref = db.doc('notifications/newReleases');
    const picked = await db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      const plan = notify.planWeekly(results, snap.exists ? snap.get('sentIds') ?? [] : undefined, Date.now());
      tx.set(ref, { sentIds: plan.remember, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
      return plan.send;
    });
    if (picked.length === 0) {
      logger.info('Không có phim mới để báo');
      return;
    }
    await getMessaging().send(notify.buildMessage(picked));
    logger.info('Đã báo phim mới', { ids: picked.map((m) => m.id) });
  },
);
