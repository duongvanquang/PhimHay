'use strict';
// Thông báo "Phim mới đang chiếu rạp" hằng tuần (logic thuần, test bằng node --test).
// Thiết kế: docs/superpowers/specs/2026-12-01-new-movie-notifications-design.md

const TOPIC = 'new_releases';
const TITLE = 'Phim mới đang chiếu rạp';
const MAX_MOVIES = 3;
const KEEP_SENT = 200;

/** Ngày ra mắt (UTC 00:00) hoặc null nếu thiếu / sai. */
function releaseTime(movie) {
  const t = Date.parse(`${movie?.release_date ?? ''}T00:00:00Z`);
  return Number.isNaN(t) ? null : t;
}

/**
 * Kế hoạch tuần này từ TMDB now_playing (VN) và các mã đã báo.
 * "Phim mới" = phim MỚI XUẤT HIỆN trong danh sách đang chiếu ở VN (không dựa vào
 * release_date — có thể là ngày ra mắt quốc tế), đã ra mắt, chưa từng báo;
 * phổ biến trước, tối đa 3. Lần chạy đầu (sentIds chưa có): chỉ ghi nhớ.
 * Trả { send: phim cần báo, remember: mã đã báo sau lần này (200 gần nhất) }.
 */
function planWeekly(results, sentIds, now) {
  const showing = (results ?? []).filter((m) => {
    const t = releaseTime(m);
    return t !== null && t <= now;
  });
  if (sentIds == null) {
    return { send: [], remember: showing.map((m) => m.id).slice(-KEEP_SENT) };
  }
  const sent = new Set(sentIds);
  const send = showing
    .filter((m) => !sent.has(m.id))
    .sort((a, b) => (b.popularity ?? 0) - (a.popularity ?? 0))
    .slice(0, MAX_MOVIES);
  return { send, remember: [...sentIds, ...send.map((m) => m.id)].slice(-KEEP_SENT) };
}

/** Tin gửi tới chủ đề new_releases; bấm vào mở phim đầu tiên. */
function buildMessage(picked) {
  return {
    topic: TOPIC,
    notification: { title: TITLE, body: picked.map((m) => m.title).join(', ') },
    data: { movieId: String(picked[0].id), mediaType: 'movie' },
    android: { notification: { channelId: 'new_movies' } },
  };
}

module.exports = { planWeekly, buildMessage, TOPIC };
