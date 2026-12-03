import 'app_symbols.dart';

/// Định dạng ngày dùng chung (lưu trữ, gọi API, mã thông báo).
class AppDates {
  AppDates._();

  static const int _yearDigits = 4;
  static const int _monthDayDigits = 2;
  static const String _padChar = AppSymbols.zero;
  static const String _dateSeparator = AppSymbols.dash;

  /// Chỉ NGÀY, dạng `yyyy-MM-dd` (không giờ, không lệch múi giờ): ngày lưu
  /// Firestore, tham số ngày của TMDB, mã nhắc trong chuông.
  static String isoDay(DateTime d) =>
      '${d.year.toString().padLeft(_yearDigits, _padChar)}$_dateSeparator'
      '${d.month.toString().padLeft(_monthDayDigits, _padChar)}$_dateSeparator'
      '${d.day.toString().padLeft(_monthDayDigits, _padChar)}';
}
