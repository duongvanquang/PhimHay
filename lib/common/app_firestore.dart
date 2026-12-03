import 'app_json_keys.dart';

/// Tên collection và trường trên Cloud Firestore / Cloud Functions.
/// PHẢI khớp firestore.rules và functions/ — đổi ở đây là đổi cả máy chủ.
class AppFirestore {
  AppFirestore._();

  // ===== Collection =====
  /// `users/{uid}/myList/{Movie.key}`: danh sách phim đã lưu.
  static const String users = 'users';
  static const String myList = 'myList';

  /// `premium/{uid}`: tài khoản đã gỡ quảng cáo.
  static const String premium = 'premium';

  /// `purchases/{purchaseKey}`: giao dịch thuộc tài khoản nào.
  static const String purchases = 'purchases';

  /// `bankOrders/{code}`: đơn chuyển khoản.
  static const String bankOrders = 'bankOrders';

  /// `admins/{uid}`: chủ app (tạo tay trên Firebase Console).
  static const String admins = 'admins';

  // ===== Trường dùng chung =====
  static const String uid = 'uid';
  static const String email = 'email';
  static const String productId = 'productId';
  static const String platform = 'platform';
  static const String amount = 'amount';
  static const String status = 'status';
  static const String createdAt = 'createdAt';
  static const String grantedAt = 'grantedAt';
  static const String purchaseKey = 'purchaseKey';
  static const String handledBy = 'handledBy';
  static const String handledAt = 'handledAt';

  // ===== Trường của phim đã lưu =====
  static const String id = AppJsonKeys.id;
  static const String mediaType = AppJsonKeys.mediaType;
  static const String title = AppJsonKeys.title;
  static const String originalTitle = 'originalTitle';
  static const String description = 'description';
  static const String rating = 'rating';
  static const String releaseDate = 'releaseDate';
  static const String genres = AppJsonKeys.genres;
  static const String runtimeMinutes = 'runtimeMinutes';
  static const String isAdult = 'isAdult';
  static const String posterPath = 'posterPath';
  static const String backdropPath = 'backdropPath';
  static const String savedAt = 'savedAt';

  // ===== Trường của đơn chuyển khoản (Cloud Function trả về) =====
  static const String code = 'code';
  static const String paidTotal = 'paidTotal';
  static const String expires = 'expires';
  static const String bin = 'bin';
  static const String account = 'account';
  static const String bank = AppJsonKeys.bank;
  static const String owner = 'owner';

  // ===== Đường dẫn tài liệu =====
  /// "admins/{uid}"
  static String adminDoc(String uid) => '$admins/$uid';

  /// "premium/{uid}"
  static String premiumDoc(String uid) => '$premium/$uid';

  /// "purchases/{purchaseKey}"
  static String purchaseDoc(String purchaseKey) => '$purchases/$purchaseKey';

  /// "bankOrders/{code}"
  static String bankOrderDoc(String code) => '$bankOrders/$code';
}
