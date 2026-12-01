import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_2026/blocs/notifications/notification_settings_cubit.dart';
import 'package:flutter_2026/models/notification_settings.dart';

import '../fakes/fake_notification_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Lần đầu, cho phép → bật cả hai, đăng ký nhận tin phim mới', () async {
    final service = FakeNotificationService();
    final settings = NotificationSettingsCubit(service);
    await settings.init();
    expect(service.permissionAsks, 1);
    expect(
      settings.state,
      const NotificationSettings(
        newMovies: true,
        savedReminders: true,
        asked: true,
      ),
    );
    expect(service.topicsEnabled, isTrue);
    await settings.close();
  });

  test('Từ chối → tắt cả hai, mở app lần sau KHÔNG hỏi lại', () async {
    final service = FakeNotificationService(grant: false);
    final settings = NotificationSettingsCubit(service);
    await settings.init();
    expect(settings.state.newMovies, isFalse);
    expect(settings.state.savedReminders, isFalse);
    expect(service.topicsEnabled, isNot(isTrue));
    await settings.close();

    final again = NotificationSettingsCubit(service);
    await again.init();
    expect(service.permissionAsks, 1);
    expect(again.state.newMovies, isFalse);
    await again.close();
  });

  test('Mở app lần sau giữ cài đặt cũ, đăng ký lại đúng như cũ', () async {
    final service = FakeNotificationService();
    final settings = NotificationSettingsCubit(service);
    await settings.init();
    await settings.setNewMovies(false);
    await settings.close();

    final again = NotificationSettingsCubit(service);
    await again.init();
    expect(again.state.newMovies, isFalse);
    expect(again.state.savedReminders, isTrue);
    expect(service.topicsEnabled, isFalse);
    await again.close();
  });

  test('Tắt "Thông báo phim mới" → hủy đăng ký, nhắc vẫn bật', () async {
    final service = FakeNotificationService();
    final settings = NotificationSettingsCubit(service);
    await settings.init();
    await settings.setNewMovies(false);
    expect(service.topicsEnabled, isFalse);
    expect(settings.state.savedReminders, isTrue);
    await settings.close();
  });

  test('Tắt nhắc phim đã lưu → chỉ đổi cài đặt (hủy nhắc do bộ điều phối làm, '
      'không xóa thông báo khác)', () async {
    final service = FakeNotificationService();
    final settings = NotificationSettingsCubit(service);
    await settings.init();
    await settings.setSavedReminders(false);
    expect(service.cancelAllCalls, 0);
    expect(settings.state.savedReminders, isFalse);
    await settings.close();
  });

  test('Đã từ chối, tự bật lại → hỏi quyền; cho phép thì bật', () async {
    final service = FakeNotificationService(grant: false);
    final settings = NotificationSettingsCubit(service);
    await settings.init();
    service.grant = true;
    await settings.setNewMovies(true);
    expect(service.permissionAsks, 2);
    expect(settings.state.newMovies, isTrue);
    expect(service.topicsEnabled, isTrue);

    service.grant = false;
    await settings.setSavedReminders(true);
    expect(settings.state.savedReminders, isFalse); // từ chối → vẫn tắt
    await settings.close();
  });

  test('Khởi tạo không chờ đăng ký nhận tin qua mạng', () async {
    final service = FakeNotificationService()..holdTopics = Completer();
    final settings = NotificationSettingsCubit(service);
    await settings.init(); // không treo dù mạng chưa trả lời
    expect(settings.state.newMovies, isTrue);
    await settings.close();
  });

  test('Hỏi quyền bị lỗi → không treo; lần sau mở app hỏi lại', () async {
    final service = FakeNotificationService()..permissionThrows = true;
    final settings = NotificationSettingsCubit(service);
    await settings.init();
    expect(settings.state.asked, isFalse);
    await settings.close();

    service.permissionThrows = false;
    final again = NotificationSettingsCubit(service);
    await again.init();
    expect(service.permissionAsks, 2);
    expect(again.state.newMovies, isTrue);
    await again.close();
  });

  test(
    'Mỗi lần mở app đăng ký / hủy lại đúng cài đặt (lần hủy trước lỗi mạng)',
    () async {
      final service = FakeNotificationService();
      final settings = NotificationSettingsCubit(service);
      await settings.init();
      await settings.setNewMovies(false);
      service.topicsEnabled = null; // giả sử lần hủy không tới máy chủ
      await settings.close();

      final again = NotificationSettingsCubit(service);
      await again.init();
      expect(service.topicsEnabled, isFalse);
      await again.close();
    },
  );

  test(
    'Bật công tắc mà quyền bị chặn → trả false để giao diện hướng dẫn',
    () async {
      final service = FakeNotificationService(grant: false);
      final settings = NotificationSettingsCubit(service);
      await settings.init();
      expect(await settings.setNewMovies(true), isFalse);
      expect(await settings.setSavedReminders(true), isFalse);
      service.grant = true;
      expect(await settings.setNewMovies(true), isTrue);
      await settings.close();
    },
  );
}
