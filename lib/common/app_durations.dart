/// Các khoảng thời gian dùng trong app (hiệu ứng, chờ gõ, chờ mạng).
class AppDurations {
  AppDurations._();

  /// Hiệu ứng nhỏ (đổi màu chip).
  static const Duration fast = Duration(milliseconds: 200);

  /// Ảnh hiện dần khi tải xong.
  static const Duration imageFade = Duration(milliseconds: 250);

  /// Một lượt vệt sáng shimmer chạy qua.
  static const Duration shimmer = Duration(milliseconds: 1300);

  /// Đợi người dùng ngừng gõ rồi mới tìm kiếm.
  static const Duration searchDebounce = Duration(milliseconds: 450);

  /// Thời gian tối đa chờ API trả lời.
  static const Duration apiTimeout = Duration(seconds: 15);

  static const Duration oneDay = Duration(days: 1);

  /// CHỈ ĐỂ THỬ: nhắc phim hiện sau khoảng này thay vì ngày ra mắt.
  static const Duration testReminderDelay = Duration(minutes: 1);

  /// Đồng hồ đếm ngược chờ chuyển khoản nhảy mỗi giây.
  static const Duration countdownTick = Duration(seconds: 1);

  /// Firebase chỉ cho xóa tài khoản khi vừa đăng nhập trong khoảng này;
  /// quá hạn thì nhắc đăng nhập lại TRƯỚC khi xóa dữ liệu.
  static const Duration recentSignIn = Duration(minutes: 5);

  /// Đơn chuyển khoản duyệt tay hiện mã QR trong khoảng này.
  static const Duration bankOrderShown = Duration(minutes: 30);
}
