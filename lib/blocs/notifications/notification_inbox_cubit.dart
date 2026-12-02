import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/app_config.dart';
import '../../common/app_storage_keys.dart';
import '../../models/app_notification.dart';

/// Danh sách thông báo trong chuông 🔔 (mới nhất trước), lưu trên máy.
/// Giữ tối đa [AppConfig.notificationInboxLimit]; cùng [AppNotification.id]
/// chỉ ghi một lần.
class NotificationInboxCubit extends Cubit<List<AppNotification>> {
  NotificationInboxCubit() : super(const []);

  static const String _key = AppStorageKeys.notificationInbox;

  /// Các lần ghi chạy lần lượt (đọc → sửa → ghi), không chen nhau làm mất dòng.
  Future<void> _queue = Future.value();

  Future<void> _serial(Future<void> Function() job) =>
      _queue = _queue.then((_) => job(), onError: (_) => job());

  int get unreadCount => state.where((n) => !n.read).length;

  /// Đọc lại danh sách đã lưu (gọi khi mở app / quay lại app).
  Future<void> load() => _serial(() async {
    final list = await _read();
    if (!isClosed) emit(list);
  });

  Future<void> add(AppNotification n) => _serial(() async {
    final list = _merge(await _read(), n);
    await _write(list);
    if (!isClosed) emit(list);
  });

  Future<void> markAllRead() => _serial(() async {
    final list = [for (final n in await _read()) n.asRead()];
    await _write(list);
    if (!isClosed) emit(list);
  });

  /// Ghi thông báo khi app đang chạy nền (không có Cubit), vd: tin đẩy nhận
  /// lúc app tắt trên Android. Mở app → [load] thấy.
  static Future<void> appendInBackground(AppNotification n) async =>
      _write(_merge(await _read(), n));

  static List<AppNotification> _merge(
    List<AppNotification> list,
    AppNotification n,
  ) {
    if (list.any((e) => e.id == n.id)) return list;
    final merged = [n, ...list]..sort((a, b) => b.at.compareTo(a.at));
    return merged.take(AppConfig.notificationInboxLimit).toList();
  }

  static Future<List<AppNotification>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload(); // có thể vừa được ghi từ luồng chạy nền
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          AppNotification.fromJson((e as Map).cast<String, Object?>()),
      ];
    } on FormatException {
      return const [];
    }
  }

  static Future<void> _write(List<AppNotification> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode([for (final n in list) n.toJson()]));
  }
}
