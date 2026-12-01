import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_2026/blocs/notifications/notification_inbox_cubit.dart';
import 'package:flutter_2026/blocs/notifications/notification_settings_cubit.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/services/content_watcher.dart';

import 'fakes/fake_notification_service.dart';

WatchedItem _item(int id, {String? title}) =>
    WatchedItem(id: 'movie-$id', title: title ?? 'Phim $id', movieId: id);

void main() {
  late NotificationInboxCubit inbox;
  late NotificationSettingsCubit settings;
  late FakeNotificationService service;
  late ContentWatcher watcher;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    service = FakeNotificationService();
    inbox = NotificationInboxCubit();
    settings = NotificationSettingsCubit(service);
    await settings.init(); // cho phép → "Thông báo phim mới" bật
    await inbox.load();
    watcher = ContentWatcher(
      inbox: inbox,
      settings: settings,
      clock: () => DateTime(2026, 12, 7, 9),
    );
  });

  tearDown(() async {
    await inbox.close();
    await settings.close();
  });

  test('Lần đầu chỉ ghi nhớ, không báo (tránh dồn hàng trăm dòng)', () async {
    await watcher.check(WatchedSource.nowPlaying, [_item(1), _item(2)]);
    expect(inbox.state, isEmpty);
  });

  test(
    'Lần sau có phim mới → 1 dòng: tiêu đề, tên phim, mở phim đầu',
    () async {
      await watcher.check(WatchedSource.nowPlaying, [_item(1), _item(2)]);
      await watcher.check(WatchedSource.nowPlaying, [
        _item(3, title: 'Avatar 3'),
        _item(1),
        _item(4, title: 'Mưa Đỏ'),
      ]);
      final n = inbox.state.single;
      expect(n.title, AppStrings.watchNowPlayingTitle(2));
      expect(n.body, 'Avatar 3, Mưa Đỏ');
      expect(n.movieId, 3);
      expect(n.read, isFalse);
    },
  );

  test(
    'Không có phim mới → không ghi; danh sách rỗng (lỗi tải) → không ghi đè',
    () async {
      await watcher.check(WatchedSource.comingSoon, [_item(1)]);
      await watcher.check(WatchedSource.comingSoon, [_item(1)]);
      await watcher.check(WatchedSource.comingSoon, const []);
      await watcher.check(WatchedSource.comingSoon, [_item(1)]);
      expect(inbox.state, isEmpty);
    },
  );

  test('Mỗi nguồn ghi nhớ riêng', () async {
    await watcher.check(WatchedSource.nowPlaying, [_item(1)]);
    await watcher.check(WatchedSource.comingSoon, [
      _item(1),
    ]); // lần đầu nguồn này
    expect(inbox.state, isEmpty);
    await watcher.check(WatchedSource.comingSoon, [_item(1), _item(9)]);
    expect(inbox.state.single.title, AppStrings.watchComingSoonTitle(1));
  });

  test('Quá 3 phim → 3 tên + "…"; phim chưa có tên → "{n} phim"', () async {
    await watcher.check(WatchedSource.vietFilms, [_item(0)]);
    await watcher.check(WatchedSource.vietFilms, [
      for (var i = 0; i <= 5; i++) _item(i),
    ]);
    expect(inbox.state.single.body, 'Phim 1, Phim 2, Phim 3, …');
    expect(inbox.state.single.title, AppStrings.watchVietFilmsTitle);

    await watcher.check(WatchedSource.freeClassics, const [
      WatchedItem(id: 'movie-1', movieId: 1),
    ]);
    await watcher.check(WatchedSource.freeClassics, const [
      WatchedItem(id: 'movie-1', movieId: 1),
      WatchedItem(id: 'movie-2', movieId: 2),
      WatchedItem(id: 'movie-3', movieId: 3),
    ]);
    final free = inbox.state.firstWhere(
      (n) => n.title == AppStrings.watchFreeClassicsTitle,
    );
    expect(free.body, AppStrings.watchCountBody(2));
    expect(free.movieId, 2);
  });

  test('"Thông báo phim mới" tắt → không ghi vào chuông', () async {
    await settings.setNewMovies(false);
    await watcher.check(WatchedSource.nowPlaying, [_item(1)]);
    await watcher.check(WatchedSource.nowPlaying, [_item(1), _item(2)]);
    expect(inbox.state, isEmpty);
  });
}
