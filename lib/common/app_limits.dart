/// Giới hạn số lượng hiển thị (số cột, số dòng, số mục).
class AppLimits {
  AppLimits._();

  /// Số cột của lưới poster.
  static const int gridColumns = 3;

  /// Số thể loại hiện dưới tên phim trên banner.
  static const int bannerGenres = 2;

  /// Chữ chỉ hiện một dòng (tiêu đề dài thì cắt bằng "...").
  static const int singleLine = 1;

  /// Số dòng mô tả ngắn (tab Sắp chiếu).
  static const int previewLines = 3;

  /// Phim chưa có điểm / chưa có thời lượng thì TMDB trả về 0.
  static const int noRating = 0;
  static const int noRuntime = 0;

  /// Phim chưa có ngày chiếu được xếp cuối danh sách Sắp chiếu.
  static const int unknownReleaseYear = 9999;

  /// Số sao tối thiểu / tối đa khi người dùng đánh giá phim.
  static const int firstStar = 1;
  static const int maxStars = 5;

  /// TMDB chấm thang 10: mỗi sao = 2 điểm.
  static const int pointsPerStar = 2;

  /// Số thao tác tối đa trong một lần ghi gộp (batch) của Firestore.
  static const int firestoreBatchWrites = 500;

  /// Chất lượng nén ảnh đại diện (0–100).
  static const int avatarQuality = 85;

  /// Số khung giả hiện khi đang tải (shimmer).
  static const int skeletonRows = 3;
  static const int skeletonPostersPerRow = 4;
  static const int skeletonGridItems = 9;
  static const int skeletonListItems = 3;
  static const int skeletonTextLines = 3;

  /// Số chữ số sau dấu phẩy của điểm (7.8).
  static const int ratingDecimals = 1;

  /// Chưa có gì: số đếm, số tiền lúc bắt đầu.
  static const int none = 0;

  /// Vị trí đầu tiên trong danh sách.
  static const int firstIndex = 0;

  /// Phim chỉ có chừng này video là phim lẻ; nhiều hơn là phim bộ.
  static const int singleVideo = 1;

  /// Số thứ tự hiện của tập đầu ("Tập 1" ứng với chỉ số [firstIndex]).
  static const int firstEpisodeNumber = 1;

  /// Bước sang tập sau.
  static const int episodeStep = 1;

  /// Điểm của phim chưa tải xong thông tin (thang 10 của TMDB).
  static const double noScore = 0;

  /// Phim miễn phí: số phim mỗi trang (cũng là số phim trên hàng ở trang
  /// chủ) và số phim tải cùng lúc (tránh gọi TMDB dồn dập).
  static const int freeMoviesPageSize = 20;
  static const int freeMoviesBatch = 8;

  /// Số Phim Việt hiện trên hàng ở trang chủ; còn lại xem ở "Xem tất cả".
  static const int vietFilmsRowLimit = 12;

  /// Phim ra từ năm này trở về trước mới có thể đã hết bản quyền (tại Mỹ, phim
  /// 1930–1977 hết bản quyền nếu không gia hạn).
  static const int lastPublicDomainYear = 1977;

  /// Số cột của lưới Phim Việt.
  static const int vietFilmColumns = 2;

  /// Chuông thông báo: quá số này thì hiện "9+".
  static const int badgeMaxCount = 9;

  /// Trang Quản trị: số đơn chờ duyệt tải tối đa.
  static const int adminOrdersMax = 100;
}
