import '../common/app_config.dart';
import '../common/app_strings.dart';
import '../common/app_tmdb.dart';
import '../common/app_tmdb_json.dart';
import '../models/genre.dart';
import '../models/home_data.dart';
import '../models/media_type.dart';
import '../models/movie.dart';
import '../models/movie_category.dart';
import '../models/video.dart';
import '../services/api_exception.dart';
import '../services/tmdb_api.dart';
import '../common/app_durations.dart';
import '../common/app_limits.dart';
import '../common/app_dates.dart';

/// Lấy phim lẻ / phim bộ từ TMDB và đổi thành [Movie]. Các trang chỉ gọi lớp này.
class MovieRepository {
  MovieRepository({TmdbApi? api}) : _api = api ?? TmdbApi();

  final TmdbApi _api;

  /// Bảng mã thể loại → tên của cả phim lẻ và phim bộ, chỉ tải một lần.
  Map<int, String>? _genreNames;

  /// Danh sách thể loại phim lẻ (cho nút "Thể loại"), chỉ tải một lần.
  List<Genre>? _movieGenres;

  /// Phiên khách TMDB để gửi đánh giá mà không cần tài khoản TMDB.
  String? _guestSessionId;

  /// Trang chủ. [type] = null: phim lẻ + phim bộ; hoặc chỉ một loại.
  Future<HomeData> loadHome({MediaType? type}) {
    switch (type) {
      case MediaType.tv:
        return _buildHome(
          featuredPath: AppTmdb.trendingTvWeek,
          rows: {
            AppStrings.rowTvTrending: AppTmdb.trendingTvWeek,
            AppStrings.rowTvAiringToday: AppTmdb.tvAiringToday,
            AppStrings.rowTvPopular: AppTmdb.tvPopular,
            AppStrings.rowTvTopRated: AppTmdb.tvTopRated,
          },
        );
      case MediaType.movie:
        return _buildHome(
          featuredPath: AppTmdb.trendingMovieWeek,
          rows: {
            AppStrings.rowMovieTrending: AppTmdb.trendingMovieWeek,
            AppStrings.rowNowPlaying: AppTmdb.movieNowPlaying,
            AppStrings.rowPopular: AppTmdb.moviePopular,
            AppStrings.rowTopRated: AppTmdb.movieTopRated,
          },
        );
      case null:
        return _buildHome(
          featuredPath: AppTmdb.trendingMovieWeek,
          rows: {
            AppStrings.rowTrending: AppTmdb.trendingMovieWeek,
            AppStrings.rowTvTrending: AppTmdb.trendingTvWeek,
            AppStrings.rowNowPlaying: AppTmdb.movieNowPlaying,
            AppStrings.rowTvPopular: AppTmdb.tvPopular,
            AppStrings.rowTopRated: AppTmdb.movieTopRated,
          },
        );
    }
  }

  /// Danh sách thể loại để người dùng chọn.
  Future<List<Genre>> loadGenres() async {
    final cached = _movieGenres;
    if (cached != null) return cached;
    final json = await _api.get(AppTmdb.genreMovieList);
    return _movieGenres = _parseGenres(json);
  }

  /// Phim phổ biến thuộc một thể loại.
  Future<List<Movie>> loadByGenre(Genre genre) => _list(
    AppTmdb.discoverMovie,
    query: {
      AppTmdb.paramWithGenres: genre.id.toString(),
      AppTmdb.paramSortBy: AppTmdb.sortPopularityDesc,
    },
  );

  /// Phim sắp ra mắt (khởi chiếu từ ngày mai trở đi), được chú ý nhiều nhất,
  /// xếp theo ngày chiếu gần nhất lên trước.
  Future<List<Movie>> loadUpcoming() async {
    final tomorrow = DateTime.now().add(AppDurations.oneDay);
    final from = AppDates.isoDay(tomorrow);
    final movies = await _list(
      AppTmdb.discoverMovie,
      query: {
        AppTmdb.paramReleaseDateFrom: from,
        AppTmdb.paramSortBy: AppTmdb.sortPopularityDesc,
        AppTmdb.paramIncludeAdult: AppTmdb.falseValue,
      },
    );
    final far = DateTime.utc(AppLimits.unknownReleaseYear);
    return movies
      ..sort((a, b) => (a.releaseDate ?? far).compareTo(b.releaseDate ?? far));
  }

  /// Tìm phim lẻ và phim bộ theo tên.
  Future<List<Movie>> search(String query) async {
    final text = query.trim();
    if (text.isEmpty) return const [];
    final movies = await _list(
      AppTmdb.searchMulti,
      query: {
        AppTmdb.paramQuery: text,
        AppTmdb.paramIncludeAdult: AppTmdb.falseValue,
      },
    );
    return movies;
  }

  /// Thông tin đầy đủ: thể loại, thời lượng, mô tả (tiếng Anh nếu chưa có tiếng Việt).
  Future<Movie> loadDetails(Movie movie) async {
    final path = AppTmdb.detailPath(movie.mediaType.path, movie.id);
    final json = await _api.get(path);
    if ((json[AppTmdbJson.overview] as String? ?? AppStrings.empty)
        .trim()
        .isEmpty) {
      final english = await _api.get(
        path,
        language: AppConfig.tmdbFallbackLanguage,
      );
      json[AppTmdbJson.overview] = english[AppTmdbJson.overview];
    }
    return Movie.fromJson(json, mediaType: movie.mediaType);
  }

  /// Phim gợi ý tương tự; nếu TMDB không có gợi ý thì lấy phim cùng loại.
  Future<List<Movie>> loadSimilar(Movie movie) async {
    final base = AppTmdb.detailPath(movie.mediaType.path, movie.id);
    final recommended = await _list(
      AppTmdb.recommendationsPath(base),
      type: movie.mediaType,
    );
    if (recommended.isNotEmpty) return recommended;
    return _list(AppTmdb.similarPath(base), type: movie.mediaType);
  }

  /// Trailer YouTube phù hợp nhất của phim; null nếu phim chưa có video.
  /// Ưu tiên: trailer > teaser > video khác; chính thức; tiếng Việt trước.
  Future<Video?> loadTrailer(Movie movie) async {
    final json = await _api.get(
      AppTmdb.videosPath(movie.mediaType.path, movie.id),
      query: {AppTmdb.paramVideoLanguage: AppConfig.tmdbVideoLanguages},
    );
    final videos = (json[AppTmdbJson.results] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(Video.fromJson)
        .where((v) => v.isYouTube)
        .toList();
    if (videos.isEmpty) return null;

    const preferred = AppConfig.tmdbVideoPreferredLanguage;
    final choices = <bool Function(Video)>[
      (v) => v.isTrailer && v.isOfficial && v.language == preferred,
      (v) => v.isTrailer && v.isOfficial,
      (v) => v.isTrailer,
      (v) => v.isTeaser,
    ];
    for (final matches in choices) {
      final found = videos.where(matches);
      if (found.isNotEmpty) return found.first;
    }
    return videos.first;
  }

  /// Gửi điểm [stars] (1–5 sao) của người dùng cho phim lên TMDB.
  /// TMDB chấm trên thang 10 nên mỗi sao = [AppLimits.pointsPerStar] điểm.
  Future<void> rate(Movie movie, int stars) async {
    final sessionId = await _loadGuestSession();
    await _api.post(
      AppTmdb.ratingPath(movie.mediaType.path, movie.id),
      query: {AppTmdb.paramGuestSessionId: sessionId},
      body: {AppTmdbJson.ratingValue: stars * AppLimits.pointsPerStar},
    );
  }

  Future<String> _loadGuestSession() async {
    final cached = _guestSessionId;
    if (cached != null) return cached;
    final json = await _api.get(AppTmdb.guestSessionNew);
    final sessionId = json[AppTmdbJson.guestSessionId];
    if (sessionId is! String) {
      throw const ApiException(AppStrings.invalidResponse);
    }
    return _guestSessionId = sessionId;
  }

  Future<HomeData> _buildHome({
    required String featuredPath,
    required Map<String, String> rows,
  }) async {
    final lists = await Future.wait(rows.values.map(_list));
    final titles = rows.keys.toList();
    final featuredIndex = rows.values.toList().indexOf(featuredPath);
    final featuredList = featuredIndex.isNegative
        ? <Movie>[]
        : lists[featuredIndex];
    final featured = featuredList.isEmpty ? null : featuredList.first;

    return HomeData(
      featured: featured,
      categories: [
        for (final (i, list) in lists.indexed)
          MovieCategory(
            title: titles[i],
            movies: list.where((m) => m.key != featured?.key).toList(),
          ),
      ].where((c) => c.movies.isNotEmpty).toList(),
    );
  }

  /// Gọi một API trả về danh sách và đổi thành [Movie].
  /// Bỏ phim không có poster và kết quả không phải phim (ví dụ diễn viên).
  Future<List<Movie>> _list(
    String path, {
    Map<String, String> query = const {},
    MediaType? type,
  }) async {
    final genreNames = await _loadGenreNames();
    final json = await _api.get(path, query: query);
    final results = (json[AppTmdbJson.results] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .where((item) {
          final mediaType = item[AppTmdbJson.mediaType];
          return mediaType == null ||
              mediaType == AppTmdb.movie ||
              mediaType == AppTmdb.tv;
        });

    // Đường dẫn /tv/... trả về phim bộ dù không ghi media_type.
    final pathType =
        type ?? (path.contains(AppTmdb.tvPathMarker) ? MediaType.tv : null);
    return results
        .map(
          (item) => Movie.fromJson(
            item,
            genreNames: genreNames,
            mediaType: item.containsKey(AppTmdbJson.mediaType)
                ? null
                : pathType,
          ),
        )
        .where((movie) => movie.posterUrl != null)
        .toList();
  }

  Future<Map<int, String>> _loadGenreNames() async {
    final cached = _genreNames;
    if (cached != null) return cached;
    final lists = await Future.wait([
      _api.get(AppTmdb.genreMovieList),
      _api.get(AppTmdb.genreTvList),
    ]);
    _movieGenres ??= _parseGenres(lists.first);
    return _genreNames = {
      for (final json in lists)
        for (final genre in _parseGenres(json)) genre.id: genre.name,
    };
  }

  List<Genre> _parseGenres(Map<String, dynamic> json) =>
      (json[AppTmdbJson.genres] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(Genre.fromJson)
          .toList();
}
