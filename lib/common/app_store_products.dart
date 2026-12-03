import 'app_json_keys.dart';
import 'app_symbols.dart';

/// Tên nền tảng thanh toán và cách đặt mã giao dịch.
class AppStoreProducts {
  AppStoreProducts._();

  // ===== Nền tảng (trường `platform` của giao dịch) =====
  static const String android = 'android';
  static const String ios = 'ios';
  static const String macos = 'macos';

  /// Chuyển khoản ngân hàng (chủ app duyệt tay).
  static const String bank = AppJsonKeys.bank;

  // ===== Mã giao dịch =====
  static const String _keySeparator = '_';
  static const String _slash = AppSymbols.slash;

  /// Mã tài liệu `purchases/{key}`: "ios_123", "bank_PHMABC..." ('/' bị đổi
  /// thành '_' vì không được có trong mã tài liệu Firestore).
  static String purchaseKey(String platform, String id) =>
      '$platform$_keySeparator$id'.replaceAll(_slash, _keySeparator);

  /// Trường JSON của giao dịch StoreKit 2 chứa mã giao dịch gốc.
  static const String originalTransactionIdKey = 'originalTransactionId';
}
