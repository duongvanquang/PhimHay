import 'app_json_keys.dart';

/// Tên khóa trong JSON TMDB trả về (và JSON gửi lên).
class AppTmdbJson {
  AppTmdbJson._();

  // ===== Phim =====
  static const String id = AppJsonKeys.id;
  static const String title = AppJsonKeys.title;
  static const String name = AppJsonKeys.name;
  static const String originalTitle = 'original_title';
  static const String originalName = 'original_name';
  static const String overview = 'overview';
  static const String voteAverage = 'vote_average';
  static const String releaseDate = 'release_date';
  static const String firstAirDate = 'first_air_date';
  static const String runtime = 'runtime';
  static const String episodeRunTime = 'episode_run_time';
  static const String adult = 'adult';
  static const String posterPath = 'poster_path';
  static const String backdropPath = 'backdrop_path';
  static const String mediaType = 'media_type';
  static const String genres = AppJsonKeys.genres;
  static const String genreIds = 'genre_ids';

  // ===== Danh sách kết quả =====
  static const String results = 'results';

  // ===== Video =====
  static const String videoKey = 'key';
  static const String videoName = AppJsonKeys.name;
  static const String videoSite = 'site';
  static const String videoType = 'type';
  static const String videoOfficial = 'official';
  static const String videoLanguage = 'iso_639_1';

  // ===== Đánh giá, phiên khách =====
  static const String ratingValue = AppJsonKeys.value;
  static const String guestSessionId = 'guest_session_id';
}
