import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_2026/blocs/notifications/notification_inbox_cubit.dart';
import 'package:flutter_2026/blocs/notifications/notification_settings_cubit.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/app_notification.dart';
import 'package:flutter_2026/pages/notifications_page.dart';
import 'package:flutter_2026/widgets/notification_bell.dart';
import 'package:flutter_2026/widgets/notification_settings_section.dart';

import 'fakes/fake_notification_service.dart';
import 'helpers/test_app.dart';

AppNotification _n(int i) => AppNotification(
  id: 'n$i',
  title: 'Phim mới đang chiếu rạp',
  body: 'Phim số $i',
  at: DateTime(2026, 12, 1, 9, i),
);

void main() {
  late NotificationInboxCubit inbox;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    inbox = NotificationInboxCubit();
    await inbox.load();
  });
  tearDown(() => inbox.close());

  Widget bell() => testApp(
    BlocProvider.value(
      value: inbox,
      child: const Scaffold(body: Center(child: NotificationBell())),
    ),
  );

  group('Chuông 🔔', () {
    testWidgets('Đếm số chưa xem; quá 9 hiện "9+"; không có thì không chấm', (
      tester,
    ) async {
      await tester.pumpWidget(bell());
      expect(find.text('0'), findsNothing);

      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => inbox.add(_n(i)));
      }
      await tester.pump();
      expect(find.text('3'), findsOneWidget);

      for (var i = 3; i < 12; i++) {
        await tester.runAsync(() => inbox.add(_n(i)));
      }
      await tester.pump();
      expect(find.text('9+'), findsOneWidget);
    });

    testWidgets('Bấm chuông → trang Thông báo; mở trang là đã xem hết', (
      tester,
    ) async {
      await tester.runAsync(() => inbox.add(_n(1)));
      await tester.pumpWidget(bell());
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationsPage), findsOneWidget);
      expect(find.text('Phim số 1'), findsOneWidget);
      expect(inbox.unreadCount, 0);
    });

    testWidgets('Chưa có gì → "Chưa có thông báo nào"', (tester) async {
      await tester.pumpWidget(bell());
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.notificationsEmpty), findsOneWidget);
    });
  });

  testWidgets('Công tắc "Thông báo phim mới": tắt → hủy nhận tin đẩy', (
    tester,
  ) async {
    final service = FakeNotificationService();
    final settings = NotificationSettingsCubit(service);
    await tester.runAsync(settings.init);
    await tester.pumpWidget(
      testApp(
        BlocProvider.value(
          value: settings,
          child: const Scaffold(body: NotificationSettingsSection()),
        ),
      ),
    );
    expect(find.text(AppStrings.settingNewMovies), findsOneWidget);
    expect(find.text(AppStrings.settingReminders), findsOneWidget);

    await tester.tap(find.text(AppStrings.settingNewMovies));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(service.topicsEnabled, isFalse);
    expect(settings.state.newMovies, isFalse);
    await settings.close();
  });

  testWidgets('Quyền bị chặn, bật công tắc → hướng dẫn mở Cài đặt của máy', (
    tester,
  ) async {
    final service = FakeNotificationService(grant: false);
    final settings = NotificationSettingsCubit(service);
    await tester.runAsync(settings.init);
    await tester.pumpWidget(
      testApp(
        BlocProvider.value(
          value: settings,
          child: const Scaffold(body: NotificationSettingsSection()),
        ),
      ),
    );
    await tester.tap(find.text(AppStrings.settingNewMovies));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text(AppStrings.notificationsBlocked), findsOneWidget);
    expect(settings.state.newMovies, isFalse);
    await settings.close();
  });

  test('Thời gian tương đối', () {
    final now = DateTime(2026, 12, 10, 15);
    expect(AppStrings.timeAgo(now, now), 'Vừa xong');
    expect(
      AppStrings.timeAgo(DateTime(2026, 12, 10, 14, 45), now),
      '15 phút trước',
    );
    expect(AppStrings.timeAgo(DateTime(2026, 12, 10, 9), now), '6 giờ trước');
    expect(AppStrings.timeAgo(DateTime(2026, 12, 9, 20), now), 'Hôm qua');
    expect(AppStrings.timeAgo(DateTime(2026, 12, 7, 9), now), '3 ngày trước');
  });
}
