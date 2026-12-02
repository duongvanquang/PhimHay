import '../common/app_config.dart';
import '../common/app_tmdb.dart';
import '../common/app_tmdb_json.dart';
import '../common/app_strings.dart';
import 'media_type.dart';
import '../common/app_limits.dart';

/// Một phim lẻ hoặc phim bộ, lấy từ TMDB.
class Movie {
  const Movie({
    required this.id,
    required this.title,
    this.originalTitle,
    required this.description,
    required this.rating,
    this.mediaType = MediaType.movie,
    this.releaseDate,
    this.genres = const [],
    this.runtimeMinutes,
    this.isAdult = false,
    this.posterPath,
    this.backdropPath,
  });

  /// Phim chỉ biết id (mở từ thông báo...), chờ tải thông tin.
  const Movie.placeholder(int id, {MediaType mediaType = MediaType.movie})
    : this(
        id: id,
        title: AppStrings.empty,
        description: AppStrings.empty,
        rating: AppLimits.noScore,
        mediaType: mediaType,
      );

  /// Khóa của phim [id] loại [type] (giống [key]).
  static String keyFor(MediaType type, int id) =>
      AppTmdb.movieKey(type.path, id);

  /// Đọc từ JSON của TMDB. Phim lẻ dùng `title`/`release_date`,
  /// phim bộ dùng `name`/`first_air_date`. Danh sách chỉ có `genre_ids`
  /// nên cần [genreNames] để đổi mã thành tên; trang chi tiết có sẵn `genres`.
  factory Movie.fromJson(
    Map<String, dynamic> json, {
    Map<int, String> genreNames = const {},
    MediaType? mediaType,
  }) {
    final type =
        mediaType ??
        (json.containsKey(AppTmdbJson.mediaType)
            ? MediaType.fromName(json[AppTmdbJson.mediaType] as String?)
            : (json.containsKey(AppTmdbJson.firstAirDate)
                  ? MediaType.tv
                  : MediaType.movie));

    final genres = json[AppTmdbJson.genres] is List
        ? (json[AppTmdbJson.genres] as List)
              .map(
                (g) => (g as Map<String, dynamic>)[AppTmdbJson.name] as String,
              )
              .toList()
        : (json[AppTmdbJson.genreIds] as List? ?? const [])
              .map((id) => genreNames[id as int])
              .whereType<String>()
              .toList();

    final title = _firstText([json[AppTmdbJson.title], json[AppTmdbJson.name]]);
    final originalTitle = _firstText([
      json[AppTmdbJson.originalTitle],
      json[AppTmdbJson.originalName],
    ]);
    final episodeRuntimes =
        json[AppTmdbJson.episodeRunTime] as List? ?? const [];

    return Movie(
      id: json[AppTmdbJson.id] as int,
      mediaType: type,
      title: title.isNotEmpty ? title : originalTitle,
      originalTitle: originalTitle.isEmpty ? null : originalTitle,
      description: (json[AppTmdbJson.overview] as String? ?? AppStrings.empty)
          .trim(),
      rating: (json[AppTmdbJson.voteAverage] as num? ?? AppLimits.noRating)
          .toDouble(),
      releaseDate: DateTime.tryParse(
        _firstText([
          json[AppTmdbJson.releaseDate],
          json[AppTmdbJson.firstAirDate],
        ]),
      ),
      genres: genres,
      runtimeMinutes:
          json[AppTmdbJson.runtime] as int? ??
          (episodeRuntimes.isEmpty ? null : episodeRuntimes.first as int?),
      isAdult: json[AppTmdbJson.adult] as bool? ?? false,
      posterPath: json[AppTmdbJson.posterPath] as String?,
      backdropPath: json[AppTmdbJson.backdropPath] as String?,
    );
  }

  final int id;
  final MediaType mediaType;
  final String title;

  /// Tên gốc (tiếng Anh / tiếng nước sản xuất). Dùng để tìm bản phát hợp pháp.
  final String? originalTitle;
  final String description;

  /// Điểm trung bình trên thang 10.
  final double rating;
  final DateTime? releaseDate;
  final List<String> genres;

  /// Thời lượng phim (phim bộ: thời lượng một tập). Chỉ có khi đã tải chi tiết.
  final int? runtimeMinutes;
  final bool isAdult;
  final String? posterPath;
  final String? backdropPath;

  /// Khóa duy nhất: phim lẻ và phim bộ có thể trùng id nên ghép thêm loại.
  String get key => keyFor(mediaType, id);

  int? get year => releaseDate?.year;

  /// Phim chưa khởi chiếu (ngày chiếu sau hôm nay) → chỉ có trailer.
  bool get isUpcoming {
    final date = releaseDate;
    if (date == null) return false;
    // Chỉ so ngày (bỏ giờ): phim chiếu hôm nay là đã ra.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(date.year, date.month, date.day).isAfter(today);
  }

  /// Ví dụ "Hành động, Phiêu lưu".
  String get genreText => genres.join(AppStrings.listSeparator);

  /// Ví dụ "2g 08p". Null khi chưa biết thời lượng.
  String? get durationText {
    final minutes = runtimeMinutes;
    if (minutes == null || minutes <= AppLimits.noRuntime) return null;
    return AppStrings.duration(
      minutes ~/ Duration.minutesPerHour,
      minutes % Duration.minutesPerHour,
    );
  }

  /// Link trang phim trên TMDB (dùng khi chia sẻ).
  String get webUrl => AppTmdb.webUrl(mediaType.path, id);

  /// Ảnh dọc (poster).
  String? get posterUrl => posterPath == null
      ? null
      : AppTmdb.imageUrl(AppConfig.posterSize, posterPath!);

  /// Ảnh ngang (cảnh trong phim). Không có thì dùng poster.
  String? get backdropUrl => backdropPath == null
      ? posterUrl
      : AppTmdb.imageUrl(AppConfig.backdropSize, backdropPath!);

  static String _firstText(List<Object?> values) {
    for (final value in values) {
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return AppStrings.empty;
  }
}
