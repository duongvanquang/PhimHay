'use strict';
// Chạy: cd functions && npm test
const test = require('node:test');
const assert = require('node:assert');
const n = require('../notify');

const NOW = Date.UTC(2026, 11, 7, 2); // thứ Hai 07/12/2026, 09:00 giờ VN
const movie = (id, release, popularity = 10, title = `Phim ${id}`) => ({
  id,
  title,
  release_date: release,
  popularity,
});

test('chọn phim MỚI xuất hiện trong danh sách đang chiếu: chưa báo, đã ra mắt, phổ biến trước, tối đa 3', () => {
  const results = [
    movie(1, '2026-12-04', 50),
    movie(2, '2026-11-30', 90),
    movie(3, '2026-10-20', 99), // ra mắt quốc tế từ lâu nhưng mới chiếu ở VN → vẫn báo
    movie(4, '2026-12-01', 70),
    movie(5, '2026-12-05', 80), // đã báo → bỏ
    movie(6, '2026-12-06', 60),
    movie(7, '2026-12-20', 100), // chưa ra mắt → bỏ
  ];
  const plan = n.planWeekly(results, [5], NOW);
  assert.deepEqual(plan.send.map((m) => m.id), [3, 2, 4]);
  assert.deepEqual(plan.remember, [5, 3, 2, 4]);
});

test('lần chạy đầu (chưa có danh sách đã báo): chỉ ghi nhớ, không gửi', () => {
  const plan = n.planWeekly([movie(1, '2026-12-04'), movie(2, '2026-12-01')], undefined, NOW);
  assert.deepEqual(plan.send, []);
  assert.deepEqual(plan.remember, [1, 2]);
});

test('không có phim mới → không gửi', () => {
  assert.deepEqual(n.planWeekly([], [], NOW).send, []);
  assert.deepEqual(n.planWeekly([movie(1, '2026-12-04')], [1], NOW).send, []);
  assert.deepEqual(n.planWeekly([movie(1, '')], [], NOW).send, []);
  assert.deepEqual(n.planWeekly(undefined, [], NOW).send, []);
});

test('tin gửi: chủ đề new_releases, tên phim nối bằng ", ", mở phim đầu', () => {
  const msg = n.buildMessage([movie(10, '2026-12-04', 1, 'Avatar 3'), movie(11, '2026-12-05', 1, 'Mưa Đỏ')]);
  assert.deepEqual(msg, {
    topic: 'new_releases',
    notification: { title: 'Phim mới đang chiếu rạp', body: 'Avatar 3, Mưa Đỏ' },
    data: { movieId: '10', mediaType: 'movie' },
    android: { notification: { channelId: 'new_movies' } },
  });
});

test('nhớ phim đã báo: thêm mới, giữ tối đa 200 gần nhất', () => {
  const old = Array.from({ length: 199 }, (_, i) => i);
  const next = n.planWeekly([movie(500, '2026-12-01', 2), movie(501, '2026-12-01', 1)], old, NOW).remember;
  assert.equal(next.length, 200);
  assert.deepEqual(next.slice(-2), [500, 501]);
  assert.equal(next[0], 1); // bỏ cái cũ nhất
});
