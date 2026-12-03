import 'app_symbols.dart';

/// Header, kiểu nội dung và đường dẫn dùng chung khi gọi API / tải ảnh.
class AppHttp {
  AppHttp._();

  static const String headerAccept = 'Accept';
  static const String headerContentType = 'Content-Type';
  static const String mimeJson = 'application/json';
  static const String mimeJsonUtf8 = 'application/json; charset=utf-8';

  /// Dấu phân cách đoạn trong đường dẫn.
  static const String pathSeparator = AppSymbols.slash;

  /// Thêm dấu / ở đầu nếu thiếu.
  static String withLeadingSlash(String path) =>
      path.startsWith(pathSeparator) ? path : '$pathSeparator$path';

  /// Ghép đường dẫn gốc và đường dẫn con (con đã có dấu / ở đầu).
  static String joinPath(String base, String path) => '$base$path';

  /// Ảnh đại diện 16:9 của video YouTube [youtubeId].
  static String youtubeThumbnail(String youtubeId) =>
      'https://i.ytimg.com/vi/$youtubeId/hqdefault.jpg';
}
