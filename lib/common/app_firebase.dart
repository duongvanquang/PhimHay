/// Cấu hình Firebase của app (dự án [projectId]) cho [DefaultFirebaseOptions]
/// (lib/firebase_options.dart). Giá trị lấy từ `flutterfire configure`; chạy
/// lại lệnh đó sẽ ghi đè lib/firebase_options.dart bằng chuỗi viết trực tiếp:
/// chép giá trị mới vào đây rồi trả file đó về dạng dùng [AppFirebase].
class AppFirebase {
  AppFirebase._();

  // ===== Dùng chung Android + iOS =====
  static const String projectId = 'flutter-2026-f11f5';
  static const String messagingSenderId = '268764257702';
  static const String storageBucket = 'flutter-2026-f11f5.firebasestorage.app';

  // ===== Android =====
  static const String androidApiKey = 'AIzaSyAai-_3WUVTVuU-vYVy_cwwJZkYpCGTbPs';
  static const String androidAppId =
      '1:268764257702:android:6a579f84e79f5c9348c367';

  // ===== iOS =====
  static const String iosApiKey = 'AIzaSyChoe2uiWA6-iSg15g8uM7bRcTpc5Q4qZQ';
  static const String iosAppId = '1:268764257702:ios:99216501ae37330f48c367';
  static const String androidClientId =
      '268764257702-0vr04tico71j27nb9nskebou4omr47v3.apps.googleusercontent.com';
  static const String iosClientId =
      '268764257702-qcn1n5if5ve42k9qe1iva5rqaa4432m6.apps.googleusercontent.com';
  static const String iosBundleId = 'com.duongvanquang.phimhay';

  /// Tên nền tảng web trong thông báo lỗi.
  static const String web = 'web';

  /// Lỗi khi chạy trên nền tảng chưa cấu hình Firebase (chỉ có Android, iOS).
  static String notConfigured(String platform) =>
      'DefaultFirebaseOptions have not been configured for $platform - '
      'you can reconfigure this by running the FlutterFire CLI again.';
}
