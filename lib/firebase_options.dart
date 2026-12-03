// Tạo bởi FlutterFire CLI; giá trị đã chuyển sang [AppFirebase]
// (lib/common/app_firebase.dart). Chạy lại `flutterfire configure` sẽ ghi đè
// file này: chép giá trị mới vào AppFirebase rồi trả file về như hiện tại.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

import 'common/app_firebase.dart';

/// [FirebaseOptions] của app theo nền tảng (chỉ cấu hình Android và iOS).
///
/// ```dart
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(AppFirebase.notConfigured(AppFirebase.web));
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      final platform => throw UnsupportedError(
        AppFirebase.notConfigured(platform.name),
      ),
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: AppFirebase.androidApiKey,
    appId: AppFirebase.androidAppId,
    messagingSenderId: AppFirebase.messagingSenderId,
    projectId: AppFirebase.projectId,
    storageBucket: AppFirebase.storageBucket,
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: AppFirebase.iosApiKey,
    appId: AppFirebase.iosAppId,
    messagingSenderId: AppFirebase.messagingSenderId,
    projectId: AppFirebase.projectId,
    storageBucket: AppFirebase.storageBucket,
    androidClientId: AppFirebase.androidClientId,
    iosClientId: AppFirebase.iosClientId,
    iosBundleId: AppFirebase.iosBundleId,
  );
}
