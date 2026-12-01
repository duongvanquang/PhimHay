import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/media_type.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/models/release_reminder.dart';
import 'package:flutter_2026/services/release_reminders.dart';

final _now = DateTime(2026, 12, 1, 10);

Movie _movie(
  int id, {
  DateTime? release,
  MediaType type = MediaType.movie,
  String title = 'Phim',
}) => Movie(
  id: id,
  title: title,
  description: '',
  rating: 7,
  mediaType: type,
  releaseDate: release,
);

void main() {
  group('Hẹn nhắc một phim', () {
    test('Phim sắp ra → nhắc 09:00 ngày ra mắt', () {
      final r = ReleaseReminders.plan(
        _movie(7, release: DateTime(2026, 12, 10), title: 'Avatar 3'),
        _now,
      )!;
      expect(r.at, DateTime(2026, 12, 10, 9));
      expect(r.title, AppStrings.reminderTitle);
      expect(r.body, AppStrings.reminderMovieBody('Avatar 3'));
      expect(r.movieId, 7);
      expect(r.mediaType, MediaType.movie);
      expect(r.id, ReleaseReminders.idFor(_movie(7)));
    });

    test('Phim bộ → "lên sóng"; mã khác phim lẻ cùng số', () {
      final r = ReleaseReminders.plan(
        _movie(
          7,
          release: DateTime(2026, 12, 10),
          type: MediaType.tv,
          title: 'Xóm Nhỏ',
        ),
        _now,
      )!;
      expect(r.body, AppStrings.reminderTvBody('Xóm Nhỏ'));
      expect(
        ReleaseReminders.idFor(_movie(7, type: MediaType.tv)),
        isNot(ReleaseReminders.idFor(_movie(7))),
      );
    });

    test('Ra mắt hôm nay / đã ra / không rõ ngày → không hẹn', () {
      expect(ReleaseReminders.plan(_movie(1, release: _now), _now), isNull);
      expect(
        ReleaseReminders.plan(_movie(1, release: DateTime(2026, 11, 30)), _now),
        isNull,
      );
      expect(ReleaseReminders.plan(_movie(1), _now), isNull);
    });
  });

  test('So danh sách trước / sau: hẹn phim mới lưu, hủy phim bỏ lưu', () {
    final soon = _movie(1, release: DateTime(2026, 12, 20));
    final released = _movie(2, release: DateTime(2026, 1, 1));
    final kept = _movie(3, release: DateTime(2026, 12, 25));

    final added = ReleaseReminders.diff([kept], [soon, released, kept], _now);
    expect(added.schedule.map((r) => r.movieId), [1]);
    expect(added.cancel, isEmpty);

    final removed = ReleaseReminders.diff([soon, kept], [kept], _now);
    expect(removed.schedule, isEmpty);
    expect(removed.cancel, [ReleaseReminders.idFor(soon)]);
  });

  test('Nhắc đã tới giờ', () {
    final past = ReleaseReminders.plan(
      _movie(1, release: DateTime(2026, 12, 2)),
      _now,
    )!;
    final future = ReleaseReminders.plan(
      _movie(2, release: DateTime(2026, 12, 20)),
      _now,
    )!;
    expect(ReleaseReminders.due([past, future], DateTime(2026, 12, 2, 9)), [
      past,
    ]);
    expect(ReleaseReminders.due([past, future], DateTime(2026, 12, 2, 8)), []);
  });

  test('Lưu / đọc lại nhắc; chuyển thành thông báo trong chuông', () {
    final r = ReleaseReminders.plan(
      _movie(5, release: DateTime(2026, 12, 9), title: 'Mai'),
      _now,
    )!;
    expect(ReleaseReminder.fromJson(r.toJson()), r);
    final n = r.toNotification();
    expect(n.id, 'reminder-${r.id}-2026-12-09');
    expect(n.at, r.at);
    expect(n.movieId, 5);
    expect(n.body, r.body);
  });
}
