import 'app_limits.dart';

/// Tất cả chữ hiển thị trong app. Muốn đổi chữ nào thì sửa ở đây.
/// Chữ có chứa giá trị thay đổi (tên phim, số phút...) là hàm ở cuối file.
class AppStrings {
  AppStrings._();

  static const String appName = 'PhimHay';

  // ===== Từ dùng chung (dùng lại ở nhiều chỗ) =====
  static const String login = 'Đăng nhập';
  static const String register = 'Đăng ký';
  static const String logout = 'Đăng xuất';
  static const String genre = 'Thể loại';
  static const String myList = 'Danh sách';
  static const String myListFull = 'Danh sách của tôi';
  static const String retry = 'Thử lại';
  static const String email = 'Email';
  static const String password = 'Mật khẩu';
  static const String fullName = 'Họ tên';
  static const String orDivider = 'hoặc';
  static const String metaSeparator = '  •  ';

  /// Kênh thông báo trên Android (người dùng thấy trong Cài đặt).
  static const String notificationChannelName = 'Phim mới';
  static const String notificationChannelDescription =
      'Phim mới, phim miễn phí mới, nhắc phim đã lưu';

  /// Chuỗi rỗng (chưa nhập gì / chưa có chữ).
  static const String empty = '';

  /// Ngăn cách các mục trong một dòng: "Hành động, Phiêu lưu".
  static const String listSeparator = ', ';
  static const String adultBadge = '18+';

  // ===== Thanh điều hướng dưới =====
  static const String tabHome = 'Trang chủ';
  static const String tabSearch = 'Tìm kiếm';
  static const String tabComingSoon = 'Sắp chiếu';

  // ===== Chip lọc trên trang chủ =====
  static const String tvSeries = 'Phim bộ';
  static const String singleMovies = 'Phim lẻ';

  // ===== Đăng nhập / Đăng ký =====
  static const String loginSubtitle = 'Chào mừng bạn quay lại!';
  static const String registerTitle = 'Tạo tài khoản';
  static const String registerSubtitle = 'Đăng ký để lưu phim yêu thích';
  static const String forgotTitle = 'Quên mật khẩu';
  static const String forgotPasswordLink = '$forgotTitle?';
  static const String forgotSubtitle =
      'Nhập email đã đăng ký, chúng tôi sẽ gửi link đặt lại mật khẩu.';
  static const String confirmPassword = 'Nhập lại mật khẩu';
  static const String sendResetLink = 'Gửi link đặt lại';
  static const String resetLinkSent =
      'Đã gửi link đặt lại mật khẩu. Hãy kiểm tra hộp thư email.';
  static const String continueWithGoogle = 'Tiếp tục với Google';
  static const String googleLogoLetter = 'G';
  static const String noAccount = 'Chưa có tài khoản?';
  static const String haveAccount = 'Đã có tài khoản?';
  static const String backToLogin = 'Quay lại đăng nhập';
  static const String guestName = 'Người dùng';

  // ===== Kiểm tra dữ liệu nhập =====
  static const String nameRequired = 'Vui lòng nhập họ tên';
  static const String nameTooShort = 'Họ tên quá ngắn';
  static const String emailRequired = 'Vui lòng nhập email';
  static const String emailInvalid = 'Email không hợp lệ';
  static const String passwordRequired = 'Vui lòng nhập mật khẩu';
  static const String confirmPasswordRequired = 'Vui lòng nhập lại mật khẩu';
  static const String passwordMismatch = 'Mật khẩu nhập lại không khớp';

  // ===== Lỗi đăng nhập (Firebase) =====
  static const String accountDisabled = 'Tài khoản này đã bị khóa.';
  static const String wrongCredentials = 'Email hoặc mật khẩu không đúng.';
  static const String emailInUse =
      'Email này đã được dùng cho một tài khoản khác.';
  static const String accountExistsOtherMethod =
      'Email này đã đăng ký bằng cách khác. Hãy đăng nhập bằng email và mật khẩu.';
  static const String tooManyAttempts =
      'Bạn thử quá nhiều lần. Vui lòng đợi một lát rồi thử lại.';
  static const String signInMethodDisabled =
      'Cách đăng nhập này chưa được bật trong Firebase.';
  static const String firebaseNotConfigured =
      'Chưa kết nối Firebase. Hãy chạy flutterfire configure rồi mở lại app.';
  static const String googleNotEnabled =
      'Chưa bật đăng nhập Google trong Firebase '
      '(Authentication → Sign-in method → Google).';
  static const String googleSignInFailed =
      'Đăng nhập Google thất bại. Vui lòng thử lại.';

  // ===== Ảnh đại diện =====
  static const String changeAvatar = 'Đổi ảnh đại diện';
  static const String takePhoto = 'Chụp ảnh';
  static const String chooseFromLibrary = 'Chọn từ thư viện';
  static const String removePhoto = 'Xóa ảnh đại diện';
  static const String cameraUnavailable =
      'Không mở được camera hoặc thư viện ảnh. Hãy kiểm tra quyền truy cập trong Cài đặt.';
  static const String avatarSaveFailed =
      'Không lưu được ảnh. Vui lòng thử lại.';

  // ===== Hàng phim trên trang chủ =====
  static const String rowTrending = 'Thịnh hành tuần này';
  static const String rowMovieTrending = 'Phim lẻ thịnh hành';
  static const String rowNowPlaying = 'Đang chiếu rạp';
  static const String rowPopular = 'Phổ biến';
  static const String rowTopRated = 'Đánh giá cao';
  static const String rowTvTrending = 'Phim bộ thịnh hành';
  static const String rowTvAiringToday = 'Phim bộ chiếu hôm nay';
  static const String rowTvPopular = 'Phim bộ phổ biến';
  static const String rowTvTopRated = 'Phim bộ đánh giá cao';

  // ===== Lọc / tìm kiếm / danh sách =====
  static const String chooseGenre = 'Chọn thể loại';
  static const String searchHint = 'Tìm phim lẻ, phim bộ...';
  static const String searchStart = 'Nhập tên phim để tìm.';
  static const String searchNoResult = 'Không tìm thấy phim nào.';
  static const String myListSaveFailed =
      'Không lưu được thay đổi vào danh sách. Thử lại sau.';
  static const String myListEmpty =
      'Chưa có phim nào. Bấm "$myList" trên phim để lưu vào đây.';

  // ===== Tải dữ liệu / lỗi API =====
  static const String loading = 'Đang tải phim...';
  static const String noMovies = 'Chưa có phim nào.';
  static const String noDescription = 'Phim chưa có mô tả.';
  static const String missingApiKey =
      'Chưa có khóa TMDB. Tạo file .env.json (xem .env.example.json) '
      'rồi chạy lại bằng F5.';
  static const String invalidApiKey = 'Khóa TMDB không hợp lệ hoặc đã hết hạn.';
  static const String noNetwork = 'Không có kết nối mạng.';
  static const String networkTimeout = 'Mạng chậm, tải quá lâu.';
  static const String serverError = 'Máy chủ đang lỗi';
  static const String unauthorized = 'Không có quyền truy cập.';
  static const String notFound = 'Không tìm thấy dữ liệu.';
  static const String requestFailed = 'Yêu cầu không thành công';
  static const String invalidResponse = 'Dữ liệu trả về không hợp lệ.';

  // ===== Nút trên phim =====
  static const String addedToList = 'Đã thêm';
  static const String info = 'Thông tin';
  static const String rate = 'Đánh giá';
  static const String share = 'Chia sẻ';

  // ===== Xem phim =====
  static const String watchTrailer = 'Xem trailer';
  static const String watchMovie = 'Xem phim';
  static const String noFreeVersion =
      'Phim chưa có bản xem miễn phí hợp pháp trong app. Mời bạn xem trailer.';
  static const String findingFreeVersion = 'Đang tìm bản phát miễn phí…';
  static const String siteInternetArchive = 'Internet Archive (archive.org)';
  static const String siteWikimediaCommons =
      'Wikimedia Commons (commons.wikimedia.org)';
  static String publicDomainSource(String site) =>
      'Nguồn: $site. Phim đã hết bản quyền (public domain), '
      'xem miễn phí hợp pháp.';
  static const String playFailed =
      'Không phát được phim. Kiểm tra mạng rồi thử lại.';
  static const String rowFreeClassics = 'Phim kinh điển xem miễn phí';
  static const String seeAll = 'Xem tất cả';
  static const String rowVietFilms = 'Phim Việt Nam xem miễn phí';
  static const String rowTetFilms = 'Phim Tết xem miễn phí';
  static const String rowAiFilms = 'Phim làm bằng AI xem miễn phí';
  static const String rowCultivationSeries = 'Phim tu tiên xem trọn bộ';

  // Phim bộ (nhiều tập)
  static const String episodesHeader = 'Danh sách tập';
  static String episode(int number) => 'Tập $number';
  static String episodeProgress(int number, int total) =>
      'Đang xem tập $number / $total';
  static String seriesLabel(String title, int episodes) =>
      '$title · $episodes tập';

  // Thông báo
  static const String reminderTitle = 'Phim đã lưu ra mắt';
  static String reminderMovieBody(String title) => '$title ra mắt hôm nay';
  static String reminderTvBody(String title) => '$title lên sóng hôm nay';
  static const String notifications = 'Thông báo';
  static String watchNowPlayingTitle(int n) => '$n phim mới đang chiếu rạp';
  static String watchComingSoonTitle(int n) => '$n phim sắp chiếu mới';
  static const String watchFreeClassicsTitle = 'Có phim miễn phí mới';
  static const String watchVietFilmsTitle = 'Có phim Việt miễn phí mới';
  static String watchCountBody(int n) => '$n phim';
  static const String notificationsEmpty = 'Chưa có thông báo nào';
  static const String settingNewMovies = 'Thông báo phim mới';
  static const String settingNewMoviesHint =
      'Phim miễn phí mới, phim mới chiếu rạp';
  static const String settingReminders = 'Nhắc khi phim đã lưu ra mắt';
  static const String notificationsBlocked =
      'Thông báo đang bị chặn. Vào Cài đặt của máy → PhimHay → Thông báo để bật.';
  static const String settingRemindersHint =
      'Báo 9 giờ sáng ngày ra mắt phim trong Danh sách của tôi';

  /// "Vừa xong", "15 phút trước", "6 giờ trước", "Hôm qua", "3 ngày trước".
  static String timeAgo(DateTime at, DateTime now) {
    final diff = now.difference(at);
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(at.year, at.month, at.day)).inDays;
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (days <= 0) {
      return diff.inMinutes < 60
          ? '${diff.inMinutes} phút trước'
          : '${diff.inHours} giờ trước';
    }
    return days == 1 ? 'Hôm qua' : '$days ngày trước';
  }

  static String vietFilmSource(String channel) =>
      'Nguồn: kênh YouTube $channel. Phim được kênh đăng miễn phí.';
  static const String loadingMore = 'Đang tải thêm phim…';

  // ===== Gỡ quảng cáo =====
  static const String removeAds = 'Gỡ quảng cáo';
  static const String storeUnavailable =
      'Gói gỡ quảng cáo chưa mở bán trên cửa hàng, hoặc chưa kết nối được. '
      'Vui lòng thử lại sau.';
  static const String removeAdsNote = 'Mua 1 lần, không phải trả theo tháng.';
  static const String removeAdsDone = 'Bạn đã gỡ quảng cáo. Cảm ơn bạn!';
  static const String restorePurchases = 'Khôi phục giao dịch đã mua';
  static const String restoreChecked = 'Đã kiểm tra giao dịch đã mua.';
  static const String purchaseSuccess = 'Đã gỡ quảng cáo. Cảm ơn bạn!';
  static const String purchasePending = 'Giao dịch đang chờ duyệt.';
  static const String purchaseFailed = 'Chưa mua được. Vui lòng thử lại.';
  static const String purchaseOwnedByOther =
      'Giao dịch này đã gắn với tài khoản khác.';
  static const String purchaseSaveFailed =
      'Đã thanh toán nhưng chưa lưu được vào tài khoản. Kiểm tra mạng rồi bấm '
      '"$restorePurchases".';
  static const String loginToBuy = 'Đăng nhập để mua gói gỡ quảng cáo.';

  // ===== Chuyển khoản VietQR (chỉ bản build với PHIMHAY_BANK=true) =====
  static const String bankTitle = 'Chuyển khoản gỡ quảng cáo';
  static const String bankAmount = 'Số tiền';
  static const String bankName = 'Ngân hàng';
  static const String bankAccount = 'Số tài khoản';
  static const String bankOwner = 'Chủ tài khoản';
  static const String bankContent = 'Nội dung';
  static const String bankNote =
      'Giữ nguyên số tiền và nội dung. Tiền thường được nhận trong ít phút; '
      'bạn có thể rời màn này, quảng cáo vẫn tự gỡ khi tiền về.';
  static const String bankExpired = 'Mã đã hết hạn.';
  static const String bankExpiredPaidHint =
      'Nếu bạn đã chuyển khoản, đừng chuyển lại: app sẽ tự gỡ quảng cáo khi tiền về.';
  static const String bankCheck = 'Tôi đã chuyển khoản';
  static const String bankNotYet =
      'Chưa nhận được tiền. Thường mất vài phút, app sẽ tự gỡ quảng cáo khi tiền về.';
  static const String bankReceived = 'Đã nhận tiền. Đang gỡ quảng cáo…';
  static const String bankRefund =
      'Tài khoản đã gỡ quảng cáo từ trước. Khoản tiền vừa chuyển sẽ được hoàn lại.';
  static const String bankManualNote =
      'Chủ app kiểm tra tiền về rồi duyệt đơn, có thể mất một lúc. Bạn có thể '
      'rời màn này, quảng cáo vẫn tự gỡ khi đơn được duyệt.';
  static const String bankNotApproved =
      'Đơn chưa được duyệt. Quảng cáo sẽ tự gỡ khi chủ app xác nhận tiền về.';
  static const String bankRejected =
      'Đơn không được duyệt. Vui lòng liên hệ hỗ trợ.';
  static const String bankCheckFailed =
      'Không kiểm tra được. Hãy xem lại mạng rồi thử lại.';
  static const String bankNewCode = 'Tạo mã mới';
  static const String bankNotConfigured =
      'Chuyển khoản chưa được bật trên máy chủ. Vui lòng thử lại sau.';
  static const String bankTooManyOrders =
      'Bạn đã tạo quá nhiều mã. Vui lòng chờ ít phút rồi thử lại.';
  static const String bankOrderFailed =
      'Không tạo được mã chuyển khoản. Kiểm tra mạng rồi thử lại.';
  static const String copy = 'Chép';
  static const String copyTransferContent = 'Chép nội dung';
  static const String copyAmount = 'Chép số tiền';
  static const String qrLabel = 'Mã VietQR để chuyển khoản';
  static const String copyAccount = 'Chép số tài khoản';
  static const String copied = 'Đã chép.';

  // ===== Quản trị (duyệt tay đơn chuyển khoản) =====
  static const String admin = 'Quản trị';
  static const String adminTitle = 'Duyệt đơn chuyển khoản';
  static const String adminEmpty = 'Không có đơn nào chờ duyệt.';
  static const String adminSearchHint = 'Tìm theo mã hoặc email';
  static const String adminApprove = 'Duyệt';
  static const String adminReject = 'Từ chối';
  static const String adminHandled = 'Đơn này đã được xử lý.';
  static const String adminBuyerPremium =
      'Người mua đã gỡ quảng cáo từ trước. Hãy từ chối đơn và hoàn tiền.';
  static const String adminFailed = 'Không xử lý được đơn. Vui lòng thử lại.';
  static const String adminLoadFailed = 'Không tải được danh sách đơn.';
  static const String adminApproveNote =
      'Chỉ duyệt khi tài khoản ngân hàng đã nhận đủ tiền với đúng nội dung. '
      'Duyệt xong không hoàn tác được.';
  static const String cancel = 'Hủy';

  // ===== Xóa tài khoản =====
  static const String deleteAccount = 'Xóa tài khoản';
  static const String deleteAccountTitle = 'Xóa tài khoản vĩnh viễn?';
  static const String deleteAccountMessage =
      'Tài khoản, danh sách phim đã lưu và ảnh đại diện sẽ bị xóa, không khôi '
      'phục được. Gói "Gỡ quảng cáo" đã mua (nếu có) cũng mất theo tài khoản.';
  static const String deleteAccountConfirm = 'Xóa vĩnh viễn';
  static const String deleteAccountDone = 'Đã xóa tài khoản.';
  static const String deleteAccountNeedsRelogin =
      'Để bảo mật, hãy đăng xuất, đăng nhập lại rồi xóa tài khoản ngay sau đó.';
  static const String deleteAccountFailed =
      'Không xóa được tài khoản. Vui lòng thử lại.';
  static const String notSignedIn = 'Bạn chưa đăng nhập.';

  // ===== Chính sách bảo mật =====
  static const String privacyPolicy = 'Chính sách bảo mật';
  static const String linkOpenFailed = 'Không mở được liên kết.';

  // ===== Ghi nguồn dữ liệu (bắt buộc theo điều khoản TMDB) =====
  static const String tmdbCredit = 'Dữ liệu phim và hình ảnh từ TMDB.';
  static const String tmdbNotice =
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  // ===== Đánh giá / chia sẻ =====
  static const String rateTitle = 'Bạn chấm phim này mấy sao?';
  static const String rateSubmit = 'Gửi đánh giá';
  static const String rateThanks = 'Cảm ơn bạn đã đánh giá!';
  static const String rateChooseStars = 'Chọn số sao trước khi gửi.';

  // ===== Tiêu đề / thông báo =====
  static const String similar = 'Phim tương tự';
  static const String featuredLabel = 'PHIM NỔI BẬT';
  static const String noTrailer = 'Phim này chưa có trailer.';

  // ===== Chữ có giá trị thay đổi =====

  /// "Mật khẩu cần ít nhất 6 ký tự"
  static String passwordTooShort(int minLength) =>
      'Mật khẩu cần ít nhất $minLength ký tự';

  /// "Có lỗi xảy ra (mã-lỗi). Vui lòng thử lại."
  static String unknownError(String code) =>
      'Có lỗi xảy ra ($code). Vui lòng thử lại.';

  /// "Tên phim (1999)"
  static String titleWithYear(String title, int year) => '$title ($year)';

  /// "Máy chủ đang lỗi (500)"
  static String withStatus(String message, int statusCode) =>
      '$message ($statusCode)';

  /// "Khởi chiếu 12/12/2026"
  static String releaseOn(DateTime date) =>
      'Khởi chiếu ${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  /// Điểm đánh giá: "7.8"
  static String rating(double value) =>
      value.toStringAsFixed(AppLimits.ratingDecimals);

  /// "Gỡ quảng cáo – 49.000 ₫"
  static String removeAdsFor(String price) => '$removeAds – $price';

  /// "49.000 ₫"
  static String vnd(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return '$buffer ₫';
  }

  /// "Đã nhận 48.000 ₫, còn thiếu 1.000 ₫. Chuyển thêm 1.000 ₫ với cùng nội dung."
  static String bankUnderpaid(int received, int missing) =>
      'Đã nhận ${vnd(received)}, còn thiếu ${vnd(missing)}. '
      'Chuyển thêm ${vnd(missing)} với cùng nội dung.';

  static String adminApproved(String code) => 'Đã duyệt $code.';
  static String adminRejected(String code) => 'Đã từ chối $code.';

  /// "Đã nhận đủ 49.000 ₫ với nội dung PHM…?"
  static String adminConfirmApprove(String code, int amount) =>
      'Đã nhận đủ ${vnd(amount)} với nội dung $code?';
  static String adminConfirmReject(String code) =>
      'Từ chối đơn $code? Nếu đã nhận tiền, nhớ hoàn lại cho người mua.';

  /// "30/11 18:05"
  static String shortTime(DateTime t) =>
      '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')} '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// "Còn 29:59"
  static String bankRemaining(Duration left) =>
      'Còn ${left.inMinutes.toString().padLeft(2, '0')}:'
      '${(left.inSeconds % 60).toString().padLeft(2, '0')}';

  /// Số trên chuông thông báo: "3", quá nhiều thì "9+".
  static String badgeCount(int count) => count > AppLimits.badgeMaxCount
      ? '${AppLimits.badgeMaxCount}+'
      : count.toString();

  /// Nhãn nút sau khi đã chấm: "Đã chấm ★4"
  static String rated(int stars) => 'Đã chấm ★$stars';

  /// Nội dung khi chia sẻ phim.
  static String shareMovie(String title, int? year, String url) =>
      '🎬 $title${year == null ? '' : ' ($year)'}\nXem thông tin phim: $url';

  /// "Thể loại: Hành động, Phiêu lưu"
  static String genreLine(String genres) => '$genre: $genres';

  /// "2g 08p" hoặc "45p"
  static String duration(int hours, int minutes) => hours == 0
      ? '${minutes}p'
      : '${hours}g ${minutes.toString().padLeft(2, '0')}p';

  /// Lỗi HTTP của các nguồn phim miễn phí: "HTTP 503".
  static String httpError(int statusCode) => 'HTTP $statusCode';
}
