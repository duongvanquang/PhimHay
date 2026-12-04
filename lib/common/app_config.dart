class AppConfig {
  AppConfig._();

  /// Đánh dấu hàm được gọi từ phía máy (vd nhận tin đẩy khi app chạy nền) để
  /// trình biên dịch giữ lại: `@pragma(AppConfig.vmEntryPoint)`.
  static const String vmEntryPoint = 'vm:entry-point';

  static const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  static const String tmdbHost = 'api.themoviedb.org';

  static const String tmdbLanguage = 'vi-VN';

  static const String tmdbFallbackLanguage = 'en-US';

  /// Ngôn ngữ video (trailer) được lấy: tiếng Việt, tiếng Anh, không ghi ngôn ngữ.
  static const String tmdbVideoLanguages = 'vi,en,null';
  static const String tmdbVideoPreferredLanguage = 'vi';

  /// Trang web TMDB, dùng làm link khi chia sẻ phim.
  static const String tmdbWebBase = 'https://www.themoviedb.org';

  static const String tmdbImageBase = 'https://image.tmdb.org/t/p/';
  static const String posterSize = 'w500';
  static const String backdropSize = 'w780';

  // ===== Kiếm tiền =====
  // App ID thật (PhimHay trên AdMob) nằm trong AndroidManifest.xml và
  // ios/Runner/Info.plist.
  // Bản release (flutter build ... --release) dùng mã banner THẬT → ra tiền.
  // Bản debug / profile luôn dùng mã TEST của Google, để bấm thử quảng cáo
  // khi phát triển mà không vi phạm chính sách AdMob.

  /// Đơn vị quảng cáo "PhimHay Banner" trên AdMob.
  static const String admobBannerAndroid = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
    defaultValue: 'ca-app-pub-9007054200591229/5299223743',
  );
  static const String admobBannerIos = String.fromEnvironment(
    'ADMOB_BANNER_IOS',
    defaultValue: 'ca-app-pub-9007054200591229/2068097738',
  );

  /// Website nhà phát triển (Firebase Hosting, thư mục hosting/).
  /// Ghi đúng địa chỉ này vào ô "Website" trên Google Play để AdMob đọc
  /// được {developerWebsite}/app-ads.txt.
  static const String developerWebsite = 'https://flutter-2026-f11f5.web.app';

  /// Trang Chính sách bảo mật (hosting/privacy.html), Google Play bắt buộc.
  static const String privacyPolicyUrl = '$developerWebsite/privacy';

  /// Mã banner TEST của Google: hiện quảng cáo mẫu, không ra tiền.
  static const String admobTestBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String admobTestBannerIos =
      'ca-app-pub-3940256099942544/2934735716';

  /// Bán "Gỡ quảng cáo" bằng chuyển khoản VietQR thay cho App Store / Google Play.
  /// CHỈ bật cho bản APK cài ngoài / web: hai cửa hàng không cho bán hàng hóa
  /// số bằng cổng thanh toán riêng. Bật: --dart-define=PHIMHAY_BANK=true
  /// Cài đặt server: docs/bank_transfer_setup.md
  static const bool bankTransfer = bool.fromEnvironment('PHIMHAY_BANK');

  /// Chuyển khoản tự động (SePay + Cloud Functions, cần gói Blaze).
  /// Mặc định false = DUYỆT TAY: chủ app xem ngân hàng rồi duyệt trong trang Quản trị
  /// (miễn phí, gói Spark). Xem docs/bank_transfer_setup.md.
  static const bool bankAuto = bool.fromEnvironment('PHIMHAY_BANK_AUTO');

  /// Tài khoản nhận tiền cho chế độ duyệt tay (build vào app, hiện trong mã QR).
  /// Truyền bằng --dart-define-from-file=<file .env có BANK_BIN, BANK_ACCOUNT,
  /// BANK_NAME, BANK_OWNER>, ví dụ dùng chung file của Lumora.
  static const String bankBin = String.fromEnvironment('BANK_BIN');
  static const String bankAccount = String.fromEnvironment('BANK_ACCOUNT');
  static const String bankName = String.fromEnvironment('BANK_NAME');
  static const String bankOwner = String.fromEnvironment('BANK_OWNER');

  static bool get hasBankInfo =>
      bankBin.isNotEmpty && bankAccount.isNotEmpty && bankOwner.isNotEmpty;

  /// CHỈ để thử trên máy: app dùng Firebase Emulator (Functions + Firestore)
  /// thay cho server thật. Bản release luôn bỏ qua cờ này (xem main.dart).
  /// Chạy emulator: firebase emulators:start --only functions,firestore --project flutter-2026-f11f5
  static const bool useEmulator = bool.fromEnvironment('PHIMHAY_EMULATOR');

  /// Giá gói khi chuyển khoản (VND). Phải khớp functions/bank.js.
  static const int removeAdsBankPrice = 49000;

  /// Mã sản phẩm "Gỡ quảng cáo", phải trùng mã tạo trên cửa hàng.
  static const String removeAdsProductId = String.fromEnvironment(
    'REMOVE_ADS_PRODUCT_ID',
    defaultValue: 'phimhay_remove_ads',
  );

  /// CHỈ ĐỂ THỬ: nhắc phim đã lưu hiện sau 1 phút thay vì ngày ra mắt
  /// (--dart-define=NOTIF_TEST_SOON=true).
  static const bool notifTestSoon = bool.fromEnvironment('NOTIF_TEST_SOON');

  /// Giờ (giờ máy) nhắc phim đã lưu vào ngày ra mắt.
  static const int reminderHour = 9;

  /// Số thông báo giữ trong chuông 🔔 (cũ hơn bị bỏ).
  static const int notificationInboxLimit = 50;

  /// Chủ đề thông báo đẩy (Firebase Cloud Messaging): phim miễn phí mới (chủ
  /// app gửi từ Firebase Console) và phim mới ra rạp (hàm máy chủ hằng tuần).
  static const String topicFreeMovies = 'free_movies';
  static const String topicNewReleases = 'new_releases';

  /// Tên app gửi kèm khi gọi Wikidata / Wikimedia Commons (họ yêu cầu app tự
  /// giới thiệu). Nên đặt tên app + cách liên hệ khi phát hành, vd:
  /// --dart-define=HTTP_USER_AGENT="TenApp/1.0 (email-lien-he)".
  static const String httpUserAgent = String.fromEnvironment(
    'HTTP_USER_AGENT',
    defaultValue: 'FlutterMovieApp/1.0',
  );

  // ===== Firebase Emulator (chỉ khi thử trên máy) =====
  /// Máy ảo Android gọi máy tính qua 10.0.2.2; simulator iOS / web dùng
  /// localhost.
  static const String emulatorHostAndroid = '10.0.2.2';
  static const String emulatorHost = 'localhost';
  static const int functionsEmulatorPort = 5001;
  static const int firestoreEmulatorPort = 8080;
}
