import 'app_json_keys.dart';

/// Khóa, mã và hằng số kỹ thuật của thông báo (kênh Android, tin đẩy FCM,
/// JSON lưu trên máy). Đổi giá trị là đổi giao thức / dữ liệu đã lưu.
class AppNotificationKeys {
  AppNotificationKeys._();

  // ===== Kênh thông báo & biểu tượng =====
  /// Mã kênh thông báo Android.
  static const String channelId = 'new_movies';

  /// Biểu tượng nhỏ của thông báo Android.
  static const String androidIcon = '@mipmap/ic_launcher';

  // ===== Múi giờ =====
  /// Múi giờ dùng khi không đọc được múi giờ máy.
  static const String fallbackTimezone = 'Asia/Ho_Chi_Minh';

  // ===== Khóa JSON (lưu SharedPreferences, payload, data của tin đẩy) =====
  static const String id = AppJsonKeys.id;
  static const String title = AppJsonKeys.title;
  static const String body = 'body';
  static const String at = 'at';
  static const String movieId = 'movieId';
  static const String mediaType = AppJsonKeys.mediaType;
  static const String read = 'read';

  // ===== Mã thông báo =====
  /// Tin đẩy không có mã riêng: `msg-` + giờ gửi tính bằng mili giây.
  static String remoteId(int? sentMillis) => 'msg-$sentMillis';

  /// Dòng nhắc trong chuông: mã theo phim + ngày ("reminder-12-2026-01-31").
  static String reminderId(int reminderId, String isoDate) =>
      'reminder-$reminderId-$isoDate';

  /// Mặt nạ để mã thông báo vừa số nguyên 32 bit dương.
  static const int idMask = 0x7fffffff;

  /// Phim bộ cộng thêm để không trùng mã với phim lẻ cùng số.
  static const int tvIdOffset = 1000000000;

  /// Ngày trống khi đọc JSON hỏng (epoch).
  static const int fallbackYear = 1970;
}
