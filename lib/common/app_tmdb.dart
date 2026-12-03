import 'app_config.dart';
import 'app_json_keys.dart';
import 'app_symbols.dart';
import 'app_tmdb_json.dart';

/// Địa chỉ API, tham số và giá trị cố định của TMDB (khớp đúng giao thức
/// TMDB, không đổi chữ).
class AppTmdb {
  AppTmdb._();

  // ===== Địa chỉ gốc =====
  static const String apiVersionPath = '/3';
  static const String baseUrl = 'https://${AppConfig.tmdbHost}$apiVersionPath';

  // ===== Loại nội dung =====
  static const String movie = 'movie';
  static const String tv = 'tv';

  /// Đường dẫn chứa đoạn này là phim bộ dù kết quả không ghi media_type.
  static const String tvPathMarker = '/tv';

  // ===== Danh sách phim =====
  static const String trendingMovieWeek = '/trending/movie/week';
  static const String trendingTvWeek = '/trending/tv/week';
  static const String tvAiringToday = '/tv/airing_today';
  static const String tvPopular = '/tv/popular';
  static const String tvTopRated = '/tv/top_rated';
  static const String movieNowPlaying = '/movie/now_playing';
  static const String moviePopular = '/movie/popular';
  static const String movieTopRated = '/movie/top_rated';

  // ===== Thể loại, khám phá, tìm kiếm =====
  static const String genreMovieList = '/genre/movie/list';
  static const String genreTvList = '/genre/tv/list';
  static const String discoverMovie = '/discover/movie';
  static const String searchMulti = '/search/multi';
  static const String guestSessionNew = '/authentication/guest_session/new';

  // ===== Đoạn đường dẫn con =====
  static const String recommendationsSuffix = '/recommendations';
  static const String similarSuffix = '/similar';
  static const String videosSuffix = '/videos';
  static const String ratingSuffix = '/rating';

  // ===== Tên tham số query =====
  static const String paramApiKey = 'api_key';
  static const String paramLanguage = 'language';
  static const String paramQuery = AppJsonKeys.query;
  static const String paramWithGenres = 'with_genres';
  static const String paramSortBy = 'sort_by';
  static const String paramIncludeAdult = 'include_adult';
  static const String paramReleaseDateFrom = 'primary_release_date.gte';
  static const String paramVideoLanguage = 'include_video_language';
  static const String paramGuestSessionId = AppTmdbJson.guestSessionId;

  // ===== Giá trị tham số =====
  static const String sortPopularityDesc = 'popularity.desc';
  static const String falseValue = 'false';

  // ===== Video =====
  static const String siteYouTube = 'YouTube';
  static const String typeTrailer = 'Trailer';
  static const String typeTeaser = 'Teaser';

  /// Dấu nối loại phim và id trong khóa phim: "movie-123".
  static const String keySeparator = AppSymbols.dash;

  /// "/movie/123".
  static String detailPath(String type, int id) => '/$type/$id';

  /// "/movie/123/videos".
  static String videosPath(String type, int id) =>
      '${detailPath(type, id)}$videosSuffix';

  /// "/movie/123/rating".
  static String ratingPath(String type, int id) =>
      '${detailPath(type, id)}$ratingSuffix';

  /// "/movie/123/recommendations" (từ [detail] = "/movie/123").
  static String recommendationsPath(String detail) =>
      '$detail$recommendationsSuffix';

  /// "/movie/123/similar" (từ [detail] = "/movie/123").
  static String similarPath(String detail) => '$detail$similarSuffix';

  /// "movie-123".
  static String movieKey(String type, int id) => '$type$keySeparator$id';

  /// Link trang phim trên TMDB (dùng khi chia sẻ).
  static String webUrl(String type, int id) =>
      '${AppConfig.tmdbWebBase}${detailPath(type, id)}';

  /// Link ảnh TMDB: [size] ví dụ w500, [path] là đường dẫn ảnh của phim.
  static String imageUrl(String size, String path) =>
      '${AppConfig.tmdbImageBase}$size$path';
}
