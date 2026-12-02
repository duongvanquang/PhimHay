import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/notification_settings.dart';
import '../../services/notification_service.dart';
import '../../common/app_storage_keys.dart';

/// Cài đặt thông báo (lưu trên máy).
/// Lần đầu [init]: hỏi quyền một lần — cho phép thì bật cả hai, từ chối thì tắt
/// cả hai và không tự hỏi lại. Người dùng bật lại công tắc → hỏi quyền lại.
class NotificationSettingsCubit extends Cubit<NotificationSettings> {
  NotificationSettingsCubit(this._service)
    : super(const NotificationSettings());

  final NotificationService _service;

  static const String _kNewMovies = AppStorageKeys.notifNewMovies;
  static const String _kReminders = AppStorageKeys.notifReminders;
  static const String _kAsked = AppStorageKeys.notifAsked;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    var settings = NotificationSettings(
      newMovies: prefs.getBool(_kNewMovies) ?? false,
      savedReminders: prefs.getBool(_kReminders) ?? false,
      asked: prefs.getBool(_kAsked) ?? false,
    );
    if (!settings.asked) {
      final granted = await _ask();
      if (granted != null) {
        settings = NotificationSettings(
          newMovies: granted,
          savedReminders: granted,
          asked: true,
        );
        await _save(settings);
      }
    }
    // Không chờ mạng; đăng ký / hủy lại mỗi lần mở app (lần trước có thể lỗi).
    _syncTopics(settings.newMovies);
    if (!isClosed) emit(settings);
  }

  /// Bật / tắt tin đẩy phim mới. Trả false nếu quyền thông báo bị chặn (giao
  /// diện hướng dẫn mở Cài đặt của máy).
  Future<bool> setNewMovies(bool on) async {
    if (on && await _ask() != true) return false;
    _syncTopics(on);
    await _update(state.copyWith(newMovies: on));
    return true;
  }

  /// Bật / tắt nhắc phim đã lưu (hẹn / hủy nhắc do bộ điều phối làm khi cài
  /// đặt đổi). Trả false nếu quyền thông báo bị chặn.
  Future<bool> setSavedReminders(bool on) async {
    if (on && await _ask() != true) return false;
    await _update(state.copyWith(savedReminders: on));
    return true;
  }

  /// Hỏi quyền; null nếu hộp hỏi lỗi (hỏi lại lần sau).
  Future<bool?> _ask() async {
    try {
      return await _service.requestPermission();
    } on Object {
      return null;
    }
  }

  void _syncTopics(bool on) =>
      unawaited(_service.setTopicsEnabled(on).catchError((Object _) {}));

  Future<void> _update(NotificationSettings settings) async {
    await _save(settings);
    if (!isClosed) emit(settings);
  }

  static Future<void> _save(NotificationSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNewMovies, s.newMovies);
    await prefs.setBool(_kReminders, s.savedReminders);
    await prefs.setBool(_kAsked, s.asked);
  }
}
