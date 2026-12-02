import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_2026/blocs/notifications/notification_inbox_cubit.dart';
import 'package:flutter_2026/blocs/notifications/notification_settings_cubit.dart';
import 'package:flutter_2026/models/app_notification.dart';
import 'package:flutter_2026/models/media_type.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/services/notification_coordinator.dart';
import 'package:flutter_2026/services/notification_service.dart';
import 'package:flutter_2026/services/release_reminders.dart';

import 'fakes/fake_notification_service.dart';

final _soon = Movie(
  id: 1,
  title: 'Avatar 3',
  description: '',
  rating: 8,
  releaseDate: DateTime(2026, 12, 10),
);

void main() {
  late FakeNotificationService service;
  late NotificationInboxCubit inbox;
  late NotificationSettingsCubit settings;
  var now = DateTime(2026, 12, 1, 10);

  Future<NotificationCoordinator> start({bool grant = true}) async {
    service.grant = grant;
    await settings.init();
    final c = NotificationCoordinator(
      service: service,
      inbox: inbox,
      settings: settings,
      clock: () => now,
    );
    await c.start();
    return c;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 1, 10);
    service = FakeNotificationService();
    inbox = NotificationInboxCubit();
    settings = NotificationSettingsCubit(service);
  });

  tearDown(() async {
    await inbox.close();
    await settings.close();
  });

  test('Lưu phim sắp ra → hẹn nhắc; bỏ lưu → hủy nhắc', () async {
    final c = await start();
    await c.onMyListChanged(const [], [_soon]);
    expect(service.scheduled.single.movieId, 1);
    await c.onMyListChanged([_soon], const []);
    expect(service.cancelled, [ReleaseReminders.idFor(_soon)]);
    await c.dispose();
  });

  group('Nhắc đi theo tài khoản', () {
    final later = Movie(
      id: 2,
      title: 'Mai 2',
      description: '',
      rating: 7,
      releaseDate: DateTime(2026, 12, 12),
    );

    test('Tự nghe danh sách đã lưu: đăng nhập → hẹn; đăng xuất (danh sách về '
        'rỗng) → hủy, kể cả khi trang chủ đã đóng', () async {
      service.grant = true;
      await settings.init();
      final lists = StreamController<List<Movie>>();
      final c = NotificationCoordinator(
        service: service,
        inbox: inbox,
        settings: settings,
        clock: () => now,
        savedLists: lists.stream,
      );
      await c.start();

      lists.add([_soon]);
      await pumpEventQueue();
      expect(service.scheduled.single.movieId, 1);

      lists.add(const []);
      await pumpEventQueue();
      expect(service.cancelled, [ReleaseReminders.idFor(_soon)]);
      await c.dispose();
      await lists.close();
    });

    test(
      'Nhắc còn treo của phim KHÔNG có trong danh sách mới (bản cũ, tài '
      'khoản trước chưa tải xong danh sách) → hủy, không báo nhầm người',
      () async {
        // Lần chạy trước đã hẹn nhắc cho _soon.
        final first = await start();
        await first.onMyListChanged(const [], [_soon]);
        await first.dispose();

        final lists = StreamController<List<Movie>>();
        final c = NotificationCoordinator(
          service: service,
          inbox: inbox,
          settings: settings,
          clock: () => now,
          savedLists: lists.stream,
        );
        await c.start();
        // Đăng xuất / tài khoản khác: danh sách rỗng.
        lists.add(<Movie>[]);
        await pumpEventQueue();
        expect(service.cancelled, [ReleaseReminders.idFor(_soon)]);

        // Tới ngày ra mắt: không vào chuông của người đang dùng.
        now = DateTime(2026, 12, 10, 9, 30);
        await c.refresh();
        expect(inbox.state, isEmpty);
        await c.dispose();
        await lists.close();
      },
    );

    test('Danh sách đổi 2 lần liền nhau (Firestore: bản cache rồi bản máy '
        'chủ) → không mất nhắc nào', () async {
      final c = await start();
      unawaited(c.onMyListChanged(const [], [_soon]));
      await c.onMyListChanged([_soon], [later, _soon]);
      await c.dispose();

      // Qua cả hai ngày ra mắt: cả hai nhắc vào chuông.
      now = DateTime(2026, 12, 13, 10);
      final again = await start();
      expect(inbox.state.map((n) => n.movieId).toSet(), {1, 2});
      await again.dispose();
    });
  });

  test('Đã tắt nhắc phim đã lưu → lưu phim không hẹn', () async {
    final c = await start(grant: false);
    await c.onMyListChanged(const [], [_soon]);
    expect(service.scheduled, isEmpty);
    await c.dispose();
  });

  test('Nhắc đã tới giờ → mở app thấy trong chuông, đúng một lần', () async {
    final c = await start();
    await c.onMyListChanged(const [], [_soon]);
    await c.dispose();

    now = DateTime(2026, 12, 10, 9, 30);
    final again = await start();
    await again.start();
    expect(inbox.state, hasLength(1));
    expect(inbox.state.single.body, service.scheduled.single.body);
    expect(inbox.state.single.movieId, 1);
    await again.dispose();
  });

  test('Tin đẩy tới lúc app đang mở → hiện thông báo + vào chuông', () async {
    final c = await start();
    service.emitReceived(
      AppNotification(
        id: 'msg-1',
        title: 'Phim mới đang chiếu rạp',
        body: 'Avatar 3',
        at: now,
        movieId: 1,
      ),
    );
    await pumpEventQueue();
    expect(inbox.state.single.id, 'msg-1');
    expect(service.shown.single.id, 'msg-1');
    await c.dispose();
  });

  test('Bấm thông báo trước khi vào trang chủ → mở phim sau khi vào', () async {
    final c = await start();
    const target = NotificationTarget(movieId: 7, mediaType: MediaType.tv);
    service.emitOpened(target);
    await pumpEventQueue();

    final opened = <NotificationTarget>[];
    c.attachOpener(opened.add);
    expect(opened, [target]);

    service.emitOpened(const NotificationTarget(movieId: 8));
    await pumpEventQueue();
    expect(opened.last.movieId, 8);
    await c.dispose();
  });

  test(
    'Chế độ thử: nhắc sau 1 phút, quá 1 phút mở app thấy trong chuông',
    () async {
      await settings.init();
      final c = NotificationCoordinator(
        service: service,
        inbox: inbox,
        settings: settings,
        clock: () => now,
        testSoon: true,
      );
      await c.start();
      await c.onMyListChanged(const [], [_soon]);
      expect(service.scheduled.single.at, now.add(const Duration(minutes: 1)));

      now = now.add(const Duration(minutes: 2));
      await c.refresh();
      expect(inbox.state.single.movieId, 1);
      await c.dispose();
    },
  );

  test('Quay lại app → chuông thấy tin nhận lúc app chạy nền', () async {
    final c = await start();
    await NotificationInboxCubit.appendInBackground(
      AppNotification(id: 'bg-1', title: 'T', body: 'B', at: now),
    );
    expect(inbox.state, isEmpty);
    await c.refresh();
    expect(inbox.state.single.id, 'bg-1');
    await c.dispose();
  });

  test('Thông báo đã mở app lúc app tắt hẳn → mở đúng phim', () async {
    service.initial = const NotificationTarget(movieId: 9);
    final c = await start();
    final opened = <NotificationTarget>[];
    c.attachOpener(opened.add);
    expect(opened.single.movieId, 9);
    await c.dispose();
  });

  group('Sửa sau review', () {
    test('Bấm thông báo TRƯỚC khi trang chủ chạy start() → vẫn mở', () async {
      await settings.init();
      final c = NotificationCoordinator(
        service: service,
        inbox: inbox,
        settings: settings,
        clock: () => now,
      );
      service.emitOpened(const NotificationTarget(movieId: 5));
      await pumpEventQueue();
      final opened = <NotificationTarget>[];
      c.attachOpener(opened.add);
      await c.start();
      expect(opened.single.movieId, 5);
      await c.dispose();
    });

    test('Thông báo mở app lúc khởi động chỉ mở MỘT lần (đăng nhập lại không mở lại)', () async {
      service
        ..initial = const NotificationTarget(movieId: 9)
        ..stickyInitial = true;
      final c = await start();
      final opened = <NotificationTarget>[];
      c.attachOpener(opened.add);
      c.detachOpener();
      await c.start(); // đăng xuất rồi đăng nhập lại
      c.attachOpener(opened.add);
      expect(opened.map((t) => t.movieId), [9]);
      await c.dispose();
    });

    test('Tắt nhắc → hủy đúng nhắc đã hẹn (không xóa thông báo khác), chuông không nhận', () async {
      final c = await start();
      await c.onMyListChanged(const [], [_soon]);
      await c.remindersChanged(on: false, saved: [_soon]);
      expect(service.cancelled, [ReleaseReminders.idFor(_soon)]);
      expect(service.cancelAllCalls, 0);

      now = DateTime(2026, 12, 10, 9, 30);
      await c.refresh();
      expect(inbox.state, isEmpty);
      await c.dispose();
    });

    test('Bật lại nhắc → hẹn lại cho phim đã lưu', () async {
      final c = await start();
      await c.remindersChanged(on: true, saved: [_soon]);
      expect(service.scheduled.single.movieId, 1);
      await c.dispose();
    });

    test('Đến giờ nhắc lúc app đang mở → ghi ngay vào chuông', () async {
      final timers = <({Duration after, void Function() run})>[];
      await settings.init();
      final c = NotificationCoordinator(
        service: service,
        inbox: inbox,
        settings: settings,
        clock: () => now,
        timer: (after, run) {
          timers.add((after: after, run: run));
          return _NoopTimer();
        },
      );
      await c.start();
      await c.onMyListChanged(const [], [_soon]);
      expect(timers.last.after, DateTime(2026, 12, 10, 9).difference(now));

      now = DateTime(2026, 12, 10, 9);
      timers.last.run();
      await pumpEventQueue();
      expect(inbox.state.single.movieId, 1);
      await c.dispose();
    });
  });
}

class _NoopTimer implements Timer {
  @override
  void cancel() {}
  @override
  bool get isActive => true;
  @override
  int get tick => 0;
}
