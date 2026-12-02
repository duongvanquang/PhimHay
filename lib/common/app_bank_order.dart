/// Đơn chuyển khoản: mã đơn, Cloud Function, thời hạn.
class AppBankOrder {
  AppBankOrder._();

  // ===== Mã đơn (phải khớp firestore.rules) =====
  static const String codePrefix = 'PHM';

  /// Bỏ chữ dễ nhầm (0/O, 1/I).
  static const String codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Số ký tự ngẫu nhiên sau [codePrefix].
  static const int codeLength = 8;

  // ===== Cloud Functions =====
  static const String region = 'asia-southeast1';
  static const String createFunction = 'bankOrderCreate';
  static const String getFunction = 'bankOrderGet';

  /// Mã lỗi Cloud Functions → lý do không tạo được đơn.
  static const String errorAlreadyExists = 'already-exists';
  static const String errorFailedPrecondition = 'failed-precondition';
  static const String errorResourceExhausted = 'resource-exhausted';
  static const String errorUnauthenticated = 'unauthenticated';
}
