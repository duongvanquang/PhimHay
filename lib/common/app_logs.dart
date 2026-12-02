/// Dòng ghi log (debugPrint) khi phát triển — người dùng không thấy.
class AppLogs {
  AppLogs._();

  static String adminOrdersLoadFailed(Object error) =>
      'Không tải được đơn: $error';

  static String adminOrderActionFailed(Object error) =>
      'Không xử lý được đơn: $error';

  static String notificationSettingsFailed(Object error) =>
      'Không khởi tạo được cài đặt thông báo: $error';

  static String usingEmulator(String host) =>
      '⚠️ Đang dùng Firebase Emulator ($host)';

  static String firebaseNotConfigured(Object error) =>
      'Firebase chưa được cấu hình: $error';

  static String googleSignInNotConfigured(Object error) =>
      'Google Sign-In chưa được cấu hình: $error';

  static String notificationTopicFailed(Object error) =>
      'Không đăng ký được chủ đề thông báo: $error';

  static String completePurchaseFailed(Object error) =>
      'completePurchase lỗi: $error';

  // ===== Mô tả ngoại lệ (toString) =====
  static String myListSaveException(Object cause) =>
      'MyListSaveException($cause)';

  static String premiumSaveException(Object cause) =>
      'PremiumSaveException($cause)';

  static String bankOrderException(String failure) =>
      'BankOrderException($failure)';

  // ===== Gọi API =====
  /// "[API] GET /movie/1 → 200"
  static String api(String message) => '[API] $message';

  /// "GET /movie/1 → 200"
  static String apiResponse(String method, String path, int status) =>
      '${method.toUpperCase()} $path → $status';

  /// "GET /movie/1 → lỗi mạng: ..."
  static String apiNetworkError(String method, String path, Object error) =>
      '${method.toUpperCase()} $path → lỗi mạng: $error';
}
