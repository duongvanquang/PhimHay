import 'app_spacing.dart';

/// Kích thước cố định: biểu tượng, nút, ảnh, thanh, đường viền.
class AppSizes {
  AppSizes._();

  // ===== Biểu tượng =====
  static const double iconXs = 11;
  static const double iconS = 16;
  static const double iconM = 24;
  static const double iconL = 26;
  static const double iconXl = 36;
  static const double iconXxl = 56;

  /// Ngôi sao trong bảng đánh giá.
  static const double iconStar = 40;

  // ===== Ảnh đại diện / logo =====
  static const double avatar = 30;
  static const double avatarLarge = 64;

  /// Biểu tượng người bên trong ảnh đại diện, tính theo cỡ ảnh.
  static const double avatarIconRatio = 0.66;
  static const double authLogo = 76;

  /// Ảnh đại diện được thu nhỏ còn tối đa cỡ này (điểm ảnh) trước khi lưu.
  static const double avatarImageMax = 512;

  /// Nút máy ảnh nhỏ ở góc ảnh đại diện.
  static const double avatarBadge = 26;

  // ===== Nút / thanh =====
  static const double buttonHeight = 50;
  static const double buttonHeightSmall = 48;
  static const double navBarHeight = 64;
  static const double chipBarHeight = 44;

  /// Vòng xoay trong nút đang tải.
  static const double buttonLoader = 22;
  static const double loaderStroke = 2.5;

  /// Vòng xoay nhỏ trong một dòng danh sách (trang Quản trị).
  static const double loaderStrokeThin = 2;

  // ===== Đường viền / đường kẻ =====
  static const double borderWidth = 1.5;
  static const double dividerThick = 2;

  /// Đường kẻ mảnh giữa các dòng danh sách.
  static const double dividerThin = 1;

  // ===== Phim =====
  static const double posterWidth = 120;
  static const double posterRowHeight = 180;
  static const double videoCardWidth = 240;

  /// Phần một dòng tên dưới ảnh thẻ video.
  static const double videoCardCaption = AppSpacing.xl * 2;

  /// Thẻ trong lưới Phim Việt (ảnh 16:9 + một dòng tên): rộng / cao.
  static const double vietFilmTileAspectRatio = 1.25;
  static const double bannerHeight = 520;
  static const double detailHeaderHeight = 260;

  /// Tỉ lệ ảnh dọc (poster) và ảnh ngang (cảnh phim).
  static const double posterAspectRatio = 2 / 3;
  static const double backdropAspectRatio = 16 / 9;

  // ===== Khung shimmer =====
  /// Chiều cao một dòng chữ giả, dòng tiêu đề giả.
  static const double skeletonLine = 12;
  static const double skeletonTitle = 18;

  /// Độ rộng dòng tiêu đề giả / nút giả, tính theo chiều rộng màn hình.
  static const double skeletonFullRatio = 1;
  static const double skeletonTitleRatio = 0.45;
  static const double skeletonButtonRatio = 0.4;

  /// Khung mã VietQR (giống Lumora).
  static const double qr = 240;

  // ===== Bố cục =====
  /// Chiều rộng tối đa của form đăng nhập/đăng ký (trên máy tính bảng).
  static const double authMaxWidth = 420;

  /// Bảng chọn thể loại cao bằng phần này của màn hình.
  static const double sheetHeightRatio = 0.6;

  /// Cuộn còn cách cuối danh sách chừng này thì tải trang tiếp.
  static const double loadMoreExtent = 800;
}
