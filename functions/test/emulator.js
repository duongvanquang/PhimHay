'use strict';
// Thử cả luồng chuyển khoản trên Firebase Emulator (không cần gói Blaze):
//   firebase emulators:exec --only auth,firestore,functions --project demo-phimhay "node functions/test/emulator.js"
// Dùng functions/.env.local (ngân hàng giả) và functions/.secret.local (SEPAY_API_KEY=khoa-thu-tren-may).
const assert = require('node:assert');

const P = 'demo-phimhay';
const FN = `http://127.0.0.1:5001/${P}/asia-southeast1`;
const DB = `http://127.0.0.1:8080/v1/projects/${P}/databases/(default)/documents`;
const KEY = 'khoa-thu-tren-may';
const ACCOUNT = '0000000000';

const post = async (url, body, headers = {}) => {
  const r = await fetch(url, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...headers },
    body: JSON.stringify(body),
  });
  const text = await r.text();
  let json = null;
  try {
    json = JSON.parse(text);
  } catch {
    // Một số phản hồi là chữ thường.
  }
  return { status: r.status, json, text };
};
const call = async (name, data, token) =>
  (await post(`${FN}/${name}`, { data }, token ? { authorization: `Bearer ${token}` } : {})).json;
const signUp = async () =>
  (
    await post('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=x', {
      returnSecureToken: true,
    })
  ).json;
const sepay = (body, key = KEY) => post(`${FN}/bankWebhook`, body, { authorization: `Apikey ${key}` });
/** Đọc Firestore bằng quyền quản trị của emulator (bỏ qua quy tắc). */
const doc = async (path) => {
  const r = await fetch(`${DB}/${path}`, { headers: { authorization: 'Bearer owner' } });
  return r.status === 200 ? (await r.json()).fields : null;
};
const transfer = (id, code, amount, extra = {}) => ({
  id,
  gateway: 'Vietcombank',
  transferType: 'in',
  transferAmount: amount,
  accountNumber: ACCOUNT,
  content: `NGUYEN VAN A chuyen tien ${code.toLowerCase()} FT26334`,
  ...extra,
});

(async () => {
  const a = await signUp();
  const b = await signUp();

  // Chưa đăng nhập → bị từ chối.
  assert.equal((await call('bankOrderCreate', { productId: 'phimhay_remove_ads' })).error.status, 'UNAUTHENTICATED');
  // Gói lạ → bị từ chối.
  assert.equal(
    (await call('bankOrderCreate', { productId: 'khong_co' }, a.idToken)).error.status,
    'INVALID_ARGUMENT',
  );

  // A tạo đơn; tạo lại thì dùng lại đơn cũ.
  const orderA = (await call('bankOrderCreate', { productId: 'phimhay_remove_ads' }, a.idToken)).result;
  assert.match(orderA.code, /^PHM[A-HJ-NP-Z2-9]{8}$/);
  assert.equal(orderA.amount, 49000);
  assert.equal(orderA.account, ACCOUNT);
  assert.equal(orderA.bin, '970436');
  assert.equal(
    (await call('bankOrderCreate', { productId: 'phimhay_remove_ads' }, a.idToken)).result.code,
    orderA.code,
  );

  // Webhook sai khóa → 401, không đụng dữ liệu.
  assert.equal((await sepay(transfer(1, orderA.code, 49000), 'sai-khoa')).status, 401);
  // Tiền ra / sai số tài khoản → bỏ qua.
  assert.equal((await sepay(transfer(2, orderA.code, 49000, { transferType: 'out' }))).status, 200);
  assert.equal((await sepay(transfer(3, orderA.code, 49000, { accountNumber: '999' }))).status, 200);
  assert.equal(await doc(`premium/${a.localId}`), null);

  // Chuyển thiếu → không gỡ quảng cáo, đơn "underpaid", app hỏi được trạng thái.
  assert.equal((await sepay(transfer(4, orderA.code, 48000))).status, 200);
  assert.equal(await doc(`premium/${a.localId}`), null);
  assert.equal((await doc(`orders/${orderA.code}`)).status.stringValue, 'underpaid');
  assert.deepEqual((await call('bankOrderGet', { code: orderA.code }, a.idToken)).result, {
    status: 'underpaid',
    amount: 49000,
    paidTotal: 48000,
  });
  // Mở lại trang → dùng lại đơn thiếu tiền để chuyển thêm (cùng mã).
  const again = (await call('bankOrderCreate', { productId: 'phimhay_remove_ads' }, a.idToken)).result;
  assert.equal(again.code, orderA.code);
  assert.equal(again.paidTotal, 48000);
  // Chuyển thêm 1.000 với cùng nội dung → đủ → gỡ quảng cáo.
  assert.equal((await sepay(transfer(7, orderA.code, 1000))).status, 200);
  assert.equal((await doc(`premium/${a.localId}`)).platform.stringValue, 'bank');
  assert.equal((await doc(`orders/${orderA.code}`)).paidTotal.integerValue, '49000');

  // B tạo đơn và chuyển đủ (nội dung bị ngân hàng chèn chữ, viết thường).
  const orderB = (await call('bankOrderCreate', { productId: 'phimhay_remove_ads' }, b.idToken)).result;
  assert.notEqual(orderB.code, orderA.code);
  assert.equal((await sepay(transfer(5, orderB.code, 49000))).status, 200);
  const premiumB = await doc(`premium/${b.localId}`);
  assert.equal(premiumB.platform.stringValue, 'bank');
  assert.equal(premiumB.purchaseKey.stringValue, `bank_${orderB.code}`);
  assert.equal((await doc(`purchases/bank_${orderB.code}`)).uid.stringValue, b.localId);
  assert.equal((await doc(`orders/${orderB.code}`)).status.stringValue, 'paid');

  // SePay gửi lại cùng giao dịch → chỉ xử lý 1 lần, không lỗi.
  assert.equal((await sepay(transfer(5, orderB.code, 49000))).status, 200);
  // B chuyển lần hai cho cùng đơn → không lỗi (ghi log để hoàn tiền tay).
  assert.equal((await sepay(transfer(6, orderB.code, 49000))).status, 200);
  // B đã gỡ quảng cáo → không tạo đơn mới được.
  assert.equal(
    (await call('bankOrderCreate', { productId: 'phimhay_remove_ads' }, b.idToken)).error.status,
    'ALREADY_EXISTS',
  );

  // Người khác không hỏi được đơn của mình.
  assert.equal((await call('bankOrderGet', { code: orderA.code }, b.idToken)).error.status, 'NOT_FOUND');
  // Đơn đã trả: lần chuyển thứ hai không đổi trạng thái.
  assert.equal((await doc(`orders/${orderB.code}`)).status.stringValue, 'paid');

  // Chuyển dư → vẫn gỡ quảng cáo (log để hoàn phần dư).
  const c = await signUp();
  const orderC = (await call('bankOrderCreate', { productId: 'phimhay_remove_ads' }, c.idToken)).result;
  assert.equal((await sepay(transfer(8, orderC.code, 490000))).status, 200);
  assert.equal((await doc(`orders/${orderC.code}`)).status.stringValue, 'paid');
  assert.ok(await doc(`premium/${c.localId}`));

  // Đã gỡ quảng cáo (vd: mua qua store) trong lúc chờ → tiền về không ghi đè, đơn "refund".
  const d = await signUp();
  const orderD = (await call('bankOrderCreate', { productId: 'phimhay_remove_ads' }, d.idToken)).result;
  const store = await fetch(`${DB}/premium/${d.localId}`, {
    method: 'PATCH',
    headers: { authorization: 'Bearer owner', 'content-type': 'application/json' },
    body: JSON.stringify({ fields: { purchaseKey: { stringValue: 'ios_9' }, platform: { stringValue: 'ios' } } }),
  });
  assert.equal(store.status, 200);
  assert.equal((await sepay(transfer(9, orderD.code, 49000))).status, 200);
  assert.equal((await doc(`orders/${orderD.code}`)).status.stringValue, 'refund');
  assert.equal((await doc(`premium/${d.localId}`)).platform.stringValue, 'ios');

  // Tiền vào không khớp đơn nào → vẫn 200 (log để kiểm tra), không đụng dữ liệu.
  assert.equal((await sepay(transfer(10, 'khong co ma', 49000))).status, 200);

  // App (không phải quản trị) không đọc được đơn của ai.
  const open = await fetch(`${DB}/orders/${orderB.code}`, { headers: { authorization: `Bearer ${b.idToken}` } });
  assert.equal(open.status, 403);

  console.log('OK: luồng chuyển khoản trên emulator đúng hết.');
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
