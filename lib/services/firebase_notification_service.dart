import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../blocs/notifications/notification_inbox_cubit.dart';
import '../common/app_config.dart';
import '../common/app_logs.dart';
import '../common/app_notification_keys.dart';
import '../common/app_strings.dart';
import '../models/app_notification.dart';
import '../models/media_type.dart';
import '../models/release_reminder.dart';
import 'notification_service.dart';

/// Tin đẩy tới khi app chạy nền / đã tắt (Android): ghi vào chuông để mở app
/// thấy. Phải là hàm cấp cao nhất (chạy ở luồng riêng).
@pragma(AppConfig.vmEntryPoint)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Luồng chạy nền: đăng ký plugin (shared_preferences) trước khi dùng.
  DartPluginRegistrant.ensureInitialized();
  await NotificationInboxCubit.appendInBackground(
    notificationFromRemote(message),
  );
}

/// Đổi tin đẩy Firebase thành dòng trong chuông.
AppNotification notificationFromRemote(RemoteMessage m) => AppNotification(
  id:
      m.messageId ??
      AppNotificationKeys.remoteId(m.sentTime?.millisecondsSinceEpoch),
  title:
      m.notification?.title ??
      (m.data[AppNotificationKeys.title] ?? AppStrings.empty).toString(),
  body:
      m.notification?.body ??
      (m.data[AppNotificationKeys.body] ?? AppStrings.empty).toString(),
  at: m.sentTime ?? DateTime.now(),
  movieId: _movieIdOf(m),
  mediaType: MediaType.fromName(
    m.data[AppNotificationKeys.mediaType] as String?,
  ),
);

int? _movieIdOf(RemoteMessage m) => int.tryParse(
  (m.data[AppNotificationKeys.movieId] ?? AppStrings.empty).toString(),
);

NotificationTarget? _targetFrom(int? movieId, String? mediaType) =>
    movieId == null
    ? null
    : NotificationTarget(
        movieId: movieId,
        mediaType: MediaType.fromName(mediaType),
      );

/// Thông báo thật: nhắc hẹn giờ + hiện tin bằng flutter_local_notifications,
/// tin đẩy theo chủ đề bằng Firebase Cloud Messaging.
/// - iOS chưa có khóa APNs (chưa có tài khoản Apple Developer): bỏ qua chủ đề.
/// - Web / desktop: không làm gì.
class FirebaseNotificationService implements NotificationService {
  FirebaseNotificationService({required this._firebaseReady});

  final bool _firebaseReady;
  final _local = FlutterLocalNotificationsPlugin();
  final _opened = StreamController<NotificationTarget>.broadcast();
  Future<void>? _initFuture;

  static bool get _mobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static const _channel = AndroidNotificationChannel(
    AppNotificationKeys.channelId,
    AppStrings.notificationChannelName,
    description: AppStrings.notificationChannelDescription,
    importance: Importance.high,
  );

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      AppNotificationKeys.channelId,
      AppStrings.notificationChannelName,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Gọi lúc mở app; gọi nhiều lần / cùng lúc đều chờ CÙNG một lần khởi tạo.
  /// Lỗi → lần gọi sau thử lại.
  Future<void> init() {
    if (!_mobile) return Future.value();
    return _initFuture ??= _init().catchError((Object e) {
      _initFuture = null;
      throw e;
    });
  }

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } on Object {
      tz.setLocalLocation(tz.getLocation(AppNotificationKeys.fallbackTimezone));
    }
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(AppNotificationKeys.androidIcon),
        // Không tự hỏi quyền lúc khởi tạo: hỏi khi vào trang chủ.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final target = _targetFromPayload(r.payload);
        if (target != null) _opened.add(target);
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    if (_firebaseReady) {
      FirebaseMessaging.onMessageOpenedApp.listen((m) async {
        await NotificationInboxCubit.appendInBackground(
          notificationFromRemote(m),
        );
        final target = _targetFrom(
          _movieIdOf(m),
          m.data[AppNotificationKeys.mediaType] as String?,
        );
        if (target != null) _opened.add(target);
      });
    }
  }

  static NotificationTarget? _targetFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final map = jsonDecode(payload) as Map<String, Object?>;
      return _targetFrom(
        (map[AppNotificationKeys.movieId] as num?)?.toInt(),
        map[AppNotificationKeys.mediaType] as String?,
      );
    } on FormatException {
      return null;
    }
  }

  static String _payload(int? movieId, MediaType type) => jsonEncode({
    AppNotificationKeys.movieId: movieId,
    AppNotificationKeys.mediaType: type.path,
  });

  @override
  Future<bool> requestPermission() async {
    if (!_mobile) return false;
    await init();
    if (Platform.isAndroid) {
      return await _local
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await _local
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  @override
  Future<void> setTopicsEnabled(bool on) async {
    if (!_mobile || !_firebaseReady) return;
    try {
      final messaging = FirebaseMessaging.instance;
      // iOS cần khóa APNs (tài khoản Apple Developer) mới nhận được tin đẩy.
      if (Platform.isIOS && await messaging.getAPNSToken() == null) return;
      for (final topic in [
        AppConfig.topicFreeMovies,
        AppConfig.topicNewReleases,
      ]) {
        on
            ? await messaging.subscribeToTopic(topic)
            : await messaging.unsubscribeFromTopic(topic);
      }
    } on Object catch (e) {
      debugPrint(AppLogs.notificationTopicFailed(e));
    }
  }

  @override
  Future<void> schedule(ReleaseReminder r) async {
    if (!_mobile) return;
    await init();
    await _local.zonedSchedule(
      id: r.id,
      scheduledDate: tz.TZDateTime.from(r.at, tz.local),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: r.title,
      body: r.body,
      payload: _payload(r.movieId, r.mediaType),
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (_mobile) await _local.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    if (_mobile) await _local.cancelAll();
  }

  @override
  Future<void> show(AppNotification n) async {
    if (!_mobile) return;
    await init();
    await _local.show(
      id: n.id.hashCode & AppNotificationKeys.idMask,
      title: n.title.isEmpty ? AppStrings.appName : n.title,
      body: n.body,
      notificationDetails: _details,
      payload: _payload(n.movieId, n.mediaType),
    );
  }

  @override
  Stream<AppNotification> get received => _mobile && _firebaseReady
      ? FirebaseMessaging.onMessage.map(notificationFromRemote)
      : const Stream.empty();

  @override
  Stream<NotificationTarget> get opened => _opened.stream;

  @override
  Future<NotificationTarget?> initialTarget() async {
    if (!_mobile) return null;
    await init();
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final t = _targetFromPayload(launch!.notificationResponse?.payload);
      if (t != null) return t;
    }
    if (!_firebaseReady) return null;
    final m = await FirebaseMessaging.instance.getInitialMessage();
    if (m == null) return null;
    await NotificationInboxCubit.appendInBackground(notificationFromRemote(m));
    return _targetFrom(
      _movieIdOf(m),
      m.data[AppNotificationKeys.mediaType] as String?,
    );
  }
}
