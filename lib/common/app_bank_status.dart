/// Trạng thái đơn chuyển khoản trên server (trường `status` của
/// `bankOrders/{code}`).
class AppBankStatus {
  AppBankStatus._();

  /// Đang chờ tiền.
  static const String pending = 'pending';

  /// Đã nhận một phần, còn thiếu.
  static const String underpaid = 'underpaid';

  /// Đã nhận đủ → mở Premium.
  static const String paid = 'paid';

  /// Đơn hết hạn / trả lại tiền.
  static const String refund = 'refund';

  /// Chủ app từ chối đơn.
  static const String rejected = 'rejected';
}
