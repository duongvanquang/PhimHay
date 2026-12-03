import 'app_symbols.dart';

/// Tên thư mục và file ảnh đại diện lưu trên máy.
class AppAvatarStorage {
  AppAvatarStorage._();

  static const String folder = 'avatars';
  static const String extension = '.jpg';

  static const String _pathSeparator = AppSymbols.slash;
  static const String _nameSeparator = AppSymbols.dash;

  /// "{base}/avatars"
  static String directoryPath(String basePath) =>
      '$basePath$_pathSeparator$folder';

  /// Mọi file của [userId] bắt đầu bằng "{userId}-".
  static String filePrefix(String userId) => '$userId$_nameSeparator';

  /// "{dir}/{userId}-{stamp}.jpg"
  static String filePath(String directory, String userId, int stamp) =>
      '$directory$_pathSeparator$userId$_nameSeparator$stamp$extension';
}
