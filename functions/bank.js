'use strict';
// Luật của đơn chuyển khoản ngân hàng (VietQR + SePay). Không đụng Firebase
// để kiểm thử độc lập (test/bank.test.js). Theo mẫu Lumora.
const crypto = require('node:crypto');

/** Gói bán bằng chuyển khoản. Giá (VND) phải khớp AppStrings trong app. */
const PRODUCTS = Object.freeze({
  phimhay_remove_ads: Object.freeze({ price: 49000 }),
});

// Bỏ các ký tự dễ nhầm (0/O, 1/I).
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const PREFIX = 'PHM';
const PENDING_MINUTES = 30;

class BankError extends Error {
  constructor(code) {
    super(code);
    this.code = code;
  }
}

const makeCode = () =>
  `${PREFIX}${Array.from({ length: 8 }, () => ALPHABET[crypto.randomInt(ALPHABET.length)]).join('')}`;

/** Ngân hàng hay chèn chữ, đổi hoa thường hoặc bỏ dấu cách quanh mã. */
function findCodes(content) {
  const text = String(content ?? '').toUpperCase().replace(/[^A-Z0-9]/g, '');
  // Lookahead để không bỏ sót mã khi chữ liền trước cũng chứa "PHM".
  return [...text.matchAll(/(?=(PHM[A-HJ-NP-Z2-9]{8}))/g)].map((m) => m[1]);
}

function createOrder(uid, productId, now) {
  const product = Object.hasOwn(PRODUCTS, productId) && PRODUCTS[productId];
  if (!product) throw new BankError('unknown-product');
  return {
    uid,
    productId,
    amount: product.price,
    status: 'pending',
    time: now,
    expires: now + PENDING_MINUTES * 60000,
  };
}

/** So khóa không để lộ qua thời gian phản hồi. SePay gửi "Apikey <khóa>". */
function sameKey(header, key) {
  if (!key) return false;
  const a = crypto.createHash('sha256').update(String(header ?? '')).digest();
  const b = crypto.createHash('sha256').update(`Apikey ${key}`).digest();
  return crypto.timingSafeEqual(a, b);
}

/**
 * Kết quả khi [amount] tiền về cho [order]. Các lần chuyển cho cùng một đơn
 * được CỘNG DỒN (người chuyển thiếu có thể chuyển thêm với cùng nội dung).
 * Trả về { status, total, excess }:
 * - 'paid': gỡ quảng cáo (tiền về trễ vẫn nhận). excess > 0 = chuyển dư → hoàn tay.
 * - 'underpaid': tổng vẫn thiếu, chưa gỡ.
 * - 'duplicate': đơn đã trả rồi lại nhận tiền → hoàn tiền tay.
 * - 'already-premium': tài khoản đã gỡ quảng cáo từ trước → hoàn tiền tay.
 */
function settle(order, amount, alreadyPremium) {
  const received = Number.isFinite(amount) && amount > 0 ? amount : 0;
  const total = (order.paidTotal ?? 0) + received;
  if (order.status === 'paid') return { status: 'duplicate', total, excess: received };
  if (total < order.amount) return { status: 'underpaid', total, excess: 0 };
  if (alreadyPremium) return { status: 'already-premium', total, excess: total };
  return { status: 'paid', total, excess: total - order.amount };
}

module.exports = { PRODUCTS, BankError, makeCode, findCodes, createOrder, sameKey, settle };
