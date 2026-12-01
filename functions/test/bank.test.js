'use strict';
// Chạy: cd functions && npm test
const test = require('node:test');
const assert = require('node:assert');
const b = require('../bank');

const T = Date.UTC(2026, 10, 30, 10);
const order = (over = {}) => ({ ...b.createOrder('u1', 'phimhay_remove_ads', T), ...over });

test('mã đơn: PHM + 8 ký tự, không có 0/O/1/I', () => {
  for (let i = 0; i < 200; i++) {
    const code = b.makeCode();
    assert.match(code, /^PHM[A-HJ-NP-Z2-9]{8}$/);
  }
});

test('tìm mã trong nội dung dù ngân hàng chèn chữ, viết thường, thêm dấu cách', () => {
  assert.deepEqual(b.findCodes('PHMABCD2345'), ['PHMABCD2345']);
  assert.deepEqual(b.findCodes('MBVCB.123.phm abcd 2345.CT tu 0123'), ['PHMABCD2345']);
  assert.deepEqual(b.findCodes('NGUYEN VAN A chuyen tien PHMPHMABCD2345 FT26'), [
    'PHMPHMABCD2',
    'PHMABCD2345',
  ]);
  assert.deepEqual(b.findCodes(''), []);
  assert.deepEqual(b.findCodes(undefined), []);
  assert.deepEqual(b.findCodes('PHM0000O111'), []);
});

test('tạo đơn: đúng giá, đang chờ, hạn 30 phút; gói lạ bị từ chối', () => {
  assert.deepEqual(order(), {
    uid: 'u1',
    productId: 'phimhay_remove_ads',
    amount: 49000,
    status: 'pending',
    time: T,
    expires: T + 30 * 60000,
  });
  assert.throws(() => b.createOrder('u1', 'khong_co', T), (e) => e.code === 'unknown-product');
  assert.throws(() => b.createOrder('u1', '__proto__', T), (e) => e.code === 'unknown-product');
});

test('so khóa webhook: đúng "Apikey <khóa>" mới nhận', () => {
  assert.equal(b.sameKey('Apikey bi-mat', 'bi-mat'), true);
  assert.equal(b.sameKey('Apikey sai', 'bi-mat'), false);
  assert.equal(b.sameKey('bi-mat', 'bi-mat'), false);
  assert.equal(b.sameKey(undefined, 'bi-mat'), false);
  assert.equal(b.sameKey('Apikey ', ''), false);
});

test('đủ tiền (kể cả trả trễ) → gỡ quảng cáo', () => {
  assert.deepEqual(b.settle(order(), 49000, false), { status: 'paid', total: 49000, excess: 0 });
  assert.equal(b.settle(order({ expires: T - 1 }), 49000, false).status, 'paid');
});

test('trả dư → vẫn gỡ quảng cáo, báo số tiền dư để hoàn tay', () => {
  assert.deepEqual(b.settle(order(), 490000, false), { status: 'paid', total: 490000, excess: 441000 });
});

test('thiếu tiền → không gỡ quảng cáo, ghi tổng đã nhận', () => {
  assert.deepEqual(b.settle(order(), 48000, false), { status: 'underpaid', total: 48000, excess: 0 });
  assert.equal(b.settle(order(), Number.NaN, false).status, 'underpaid');
  assert.equal(b.settle(order(), Number.NaN, false).total, 0);
});

test('chuyển thêm cho đơn thiếu tiền → cộng dồn, đủ thì gỡ quảng cáo', () => {
  const short = order({ status: 'underpaid', paidTotal: 48000 });
  assert.deepEqual(b.settle(short, 1000, false), { status: 'paid', total: 49000, excess: 0 });
  assert.deepEqual(b.settle(short, 500, false), { status: 'underpaid', total: 48500, excess: 0 });
});

test('đơn đã trả rồi lại nhận tiền → báo nhận lần hai (hoàn tiền tay)', () => {
  assert.equal(b.settle(order({ status: 'paid', paidTotal: 49000 }), 49000, false).status, 'duplicate');
});

test('tài khoản đã gỡ quảng cáo (vd: mua qua store lúc chờ) → báo hoàn tiền tay', () => {
  assert.equal(b.settle(order(), 49000, true).status, 'already-premium');
});
