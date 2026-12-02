import 'app_strings.dart';

/// Theo dõi nguồn phim để báo "có phim mới" trong chuông thông báo.
class AppContentWatcher {
  AppContentWatcher._();

  /// Số mã đã thấy tối đa lưu trên máy cho mỗi nguồn.
  static const int keepSeen = 1000;

  /// Số tên phim tối đa hiện trong nội dung một dòng thông báo.
  static const int maxNames = 3;

  /// Phần thêm vào cuối khi còn phim chưa liệt kê hết.
  static const String moreSuffix = '…';

  /// Khóa lưu các mã đã thấy của nguồn [source] (tên enum).
  static String seenKey(String source) => 'watch_$source';

  /// Mã dòng thông báo: nguồn, thời điểm và mã phim mới đầu tiên.
  static String notificationId(String source, int millis, String firstId) =>
      'watch-$source-$millis-$firstId';

  /// "A, B, C, …" khi còn thêm phim.
  static String withMore(String shown) =>
      '$shown${AppStrings.listSeparator}$moreSuffix';
}
