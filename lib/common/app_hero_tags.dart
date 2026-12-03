import 'app_json_keys.dart';
import 'app_symbols.dart';

/// Tên "hero" (ảnh poster bay sang trang chi tiết). Mỗi chỗ hiện poster dùng
/// một tiền tố riêng để hai poster cùng phim trên một màn hình không trùng tên.
class AppHeroTags {
  AppHeroTags._();

  static const String free = 'free';
  static const String homeMyList = 'home-mylist';
  static const String genre = 'genre';
  static const String featured = 'featured';
  static const String myList = 'mylist';
  static const String search = AppJsonKeys.search;

  static const String _separator = AppSymbols.dash;
  static const String _comingSoon = 'coming';
  static const String _similar = 'similar';
  static const String _notification = 'notif';
  static const String _notificationOpen = 'notif-open';

  /// "search-movie-123": tiền tố + khóa phim.
  static String of(String prefix, String movieKey) =>
      '$prefix$_separator$movieKey';

  /// Poster ở tab Sắp chiếu.
  static String comingSoon(String movieKey) => of(_comingSoon, movieKey);

  /// Tiền tố cho lưới "Phim tương tự" của phim [movieKey].
  static String similar(String movieKey) => of(_similar, movieKey);

  /// Mở phim từ một dòng trong trang Thông báo.
  static String notification(String notificationId) =>
      of(_notification, notificationId);

  /// Mở phim khi bấm thông báo hệ thống.
  static String notificationOpen(String movieKey) =>
      of(_notificationOpen, movieKey);
}
