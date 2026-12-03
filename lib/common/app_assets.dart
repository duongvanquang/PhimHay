class AppAssets {
  AppAssets._();

  static const String appIcon = 'assets/icon/app_icon.png';

  /// Danh sách phim Việt + phim Tết xem miễn phí ([FilmCatalog]).
  static const String vietFilms = 'assets/data/viet_films.json';

  /// Danh sách phim kinh điển xem miễn phí, mã TMDB ([FilmCatalog]).
  static const String freeClassics = 'assets/data/free_classics.json';

  /// Danh sách phim làm bằng AI xem miễn phí, trên kênh YouTube của tác giả
  /// ([FilmCatalog]).
  static const String aiFilms = 'assets/data/ai_films.json';

  /// Danh sách phim hoạt hình tu tiên trọn bộ (mã YouTube từng tập), trên kênh
  /// YouTube chính thức của hãng làm phim ([FilmCatalog]).
  static const String cultivationSeries = 'assets/data/cultivation_series.json';
}
