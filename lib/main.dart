import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'common/app_config.dart';
import 'common/app_logs.dart';
import 'repositories/film_catalog.dart';
import 'services/ad_service.dart';
import 'services/auth_service.dart';
import 'services/bank_order_service.dart';
import 'services/firebase_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();
  if (AppConfig.useEmulator && !kReleaseMode && AuthService.instance.isReady) {
    _useEmulators();
  }
  final ads = AdService();
  unawaited(ads.init()); // Không chờ: quảng cáo tải sau, app mở ngay.
  final ready = AuthService.instance.isReady;
  if (ready && !kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    // Tin đẩy tới khi app chạy nền / đã tắt → ghi vào chuông.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  final notifications = FirebaseNotificationService(firebaseReady: ready);
  unawaited(notifications.init());
  // Danh sách phim miễn phí (file JSON trong assets, đọc rất nhanh).
  final filmCatalog = await FilmCatalog.load(rootBundle);
  runApp(
    MyApp(
      filmCatalog: filmCatalog,
      adService: ads,
      notificationService: notifications,
    ),
  );
}

/// Chỉ khi thử trên máy: Functions + Firestore chạy ở Firebase Emulator.
/// Đăng nhập vẫn dùng tài khoản thật.
void _useEmulators() {
  final host = !kIsWeb && Platform.isAndroid
      ? AppConfig.emulatorHostAndroid
      : AppConfig.emulatorHost;
  FirebaseFunctions.instanceFor(region: FirebaseBankOrderService.region)
      .useFunctionsEmulator(host, AppConfig.functionsEmulatorPort);
  FirebaseFirestore.instance.useFirestoreEmulator(
    host,
    AppConfig.firestoreEmulatorPort,
  );
  debugPrint(AppLogs.usingEmulator(host));
}
