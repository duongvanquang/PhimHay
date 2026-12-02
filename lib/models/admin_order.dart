import '../common/app_config.dart';

/// Đơn chuyển khoản chờ duyệt trong trang Quản trị.
class AdminOrder {
  const AdminOrder({
    required this.code,
    required this.uid,
    required this.email,
    required this.amount,
    required this.createdAt,
    this.productId = AppConfig.removeAdsProductId,
  });

  /// Nội dung chuyển khoản người mua phải ghi.
  final String code;
  final String uid, email, productId;
  final int amount;
  final DateTime createdAt;
}
