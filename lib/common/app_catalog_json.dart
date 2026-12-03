import 'app_json_keys.dart';

/// Tên khóa riêng của các file JSON danh sách phim (`assets/data/*.json`).
/// Khóa dùng chung ("name", "title", "year") ở [AppJsonKeys].
class AppCatalogJson {
  AppCatalogJson._();

  /// Khóa kênh → {"name": tên kênh, "note": ghi chú kiểm tra}.
  static const String channels = 'channels';

  /// Danh sách phim (phim Việt; phim kinh điển).
  static const String films = 'films';

  /// Danh sách phim Tết (hàng riêng trên trang chủ).
  static const String tet = 'tet';

  // ===== Một phim =====
  static const String youtubeId = 'youtubeId';
  static const String channel = 'channel';
  static const String tmdbId = 'tmdbId';

  /// Phim bộ: mã YouTube các tập, theo thứ tự tập 1, 2, 3...
  static const String episodes = 'episodes';
}
