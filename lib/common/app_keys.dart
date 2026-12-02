import 'package:flutter/foundation.dart';

/// Khóa của widget (để test tìm đúng nút).
class AppKeys {
  AppKeys._();

  static const String _star = 'star-';

  /// Ngôi sao thứ [star] trong bảng đánh giá.
  static ValueKey<String> star(int star) => ValueKey('$_star$star');
}
