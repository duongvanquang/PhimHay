import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_2026/blocs/notifications/notification_inbox_cubit.dart';
import 'package:flutter_2026/common/app_config.dart';
import 'package:flutter_2026/models/app_notification.dart';
import 'package:flutter_2026/models/media_type.dart';

AppNotification _n(String id, {int minute = 0, int? movieId}) =>
    AppNotification(
      id: id,
      title: 'Tiêu đề $id',
      body: 'Nội dung $id',
      at: DateTime(2026, 12, 1, 9, minute),
      movieId: movieId,
      mediaType: MediaType.movie,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Thông báo mới nhất lên đầu, đếm số chưa xem', () async {
    final inbox = NotificationInboxCubit();
    await inbox.load();
    await inbox.add(_n('a', minute: 1));
    await inbox.add(_n('b', minute: 2));
    expect(inbox.state.map((n) => n.id), ['b', 'a']);
    expect(inbox.unreadCount, 2);
    await inbox.close();
  });

  test('Cùng một tin tới hai lần → chỉ một dòng', () async {
    final inbox = NotificationInboxCubit();
    await inbox.load();
    await inbox.add(_n('a'));
    await inbox.add(_n('a'));
    expect(inbox.state, hasLength(1));
    await inbox.close();
  });

  test(
    'Giữ tối đa ${AppConfig.notificationInboxLimit}, bỏ cái cũ nhất',
    () async {
      final inbox = NotificationInboxCubit();
      await inbox.load();
      for (var i = 0; i <= AppConfig.notificationInboxLimit; i++) {
        await inbox.add(_n('n$i', minute: i));
      }
      expect(inbox.state, hasLength(AppConfig.notificationInboxLimit));
      expect(inbox.state.map((n) => n.id), isNot(contains('n0')));
      await inbox.close();
    },
  );

  test('Đánh dấu đã xem; mở lại app vẫn đọc được danh sách', () async {
    final inbox = NotificationInboxCubit();
    await inbox.load();
    await inbox.add(_n('a', movieId: 42));
    await inbox.markAllRead();
    expect(inbox.unreadCount, 0);
    await inbox.close();

    final again = NotificationInboxCubit();
    await again.load();
    expect(again.state.single.id, 'a');
    expect(again.state.single.movieId, 42);
    expect(again.state.single.read, isTrue);
    await again.close();
  });

  test(
    'Tin nhận lúc app chạy nền được ghi, mở app thấy trong chuông',
    () async {
      await NotificationInboxCubit.appendInBackground(_n('bg'));
      final inbox = NotificationInboxCubit();
      await inbox.load();
      expect(inbox.state.single.id, 'bg');
      expect(inbox.unreadCount, 1);
      await inbox.close();
    },
  );

  test('Nhiều lần ghi cùng lúc → không mất dòng nào', () async {
    final inbox = NotificationInboxCubit();
    await inbox.load();
    await Future.wait([
      inbox.add(_n('a', minute: 1)),
      inbox.add(_n('b', minute: 2)),
      inbox.add(_n('c', minute: 3)),
      inbox.markAllRead(),
      inbox.add(_n('d', minute: 4)),
    ]);
    expect(inbox.state.map((n) => n.id).toSet(), {'a', 'b', 'c', 'd'});
    final again = NotificationInboxCubit();
    await again.load();
    expect(again.state, hasLength(4));
    await inbox.close();
    await again.close();
  });
}
