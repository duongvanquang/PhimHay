import 'dart:async';

import 'package:flutter_2026/models/app_notification.dart';
import 'package:flutter_2026/models/release_reminder.dart';
import 'package:flutter_2026/services/notification_service.dart';

/// Dịch vụ thông báo giả: ghi lại mọi lệnh, test tự phát tin đến / bấm mở.
class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.grant = true, this.initial});

  /// Người dùng cho phép thông báo khi được hỏi.
  bool grant;

  /// Có giá trị → hộp hỏi quyền "treo" tới khi test complete (mô phỏng người
  /// dùng trả lời chậm, dữ liệu trang chủ về trước).
  Completer<void>? holdPermission;

  /// Có giá trị → đăng ký / hủy chủ đề "treo" (mô phỏng mạng chậm / mất mạng).
  Completer<void>? holdTopics;

  /// Hộp hỏi quyền báo lỗi (vd: Android "đang có yêu cầu khác").
  bool permissionThrows = false;
  int permissionAsks = 0;
  bool? topicsEnabled;
  final List<ReleaseReminder> scheduled = [];
  final List<int> cancelled = [];
  int cancelAllCalls = 0;
  final List<AppNotification> shown = [];

  /// Thông báo đã mở app lúc app tắt hẳn.
  NotificationTarget? initial;

  /// Giống plugin thật: đọc lại vẫn trả cùng thông báo cũ (không tự xóa).
  bool stickyInitial = false;

  final _received = StreamController<AppNotification>.broadcast();
  final _opened = StreamController<NotificationTarget>.broadcast();

  void emitReceived(AppNotification n) => _received.add(n);
  void emitOpened(NotificationTarget t) => _opened.add(t);

  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    await holdPermission?.future;
    if (permissionThrows) throw StateError('permission request in progress');
    return grant;
  }

  @override
  Future<void> setTopicsEnabled(bool on) async {
    topicsEnabled = on;
    await holdTopics?.future;
  }

  @override
  Future<void> schedule(ReleaseReminder r) async => scheduled.add(r);

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Future<void> cancelAll() async => cancelAllCalls++;

  @override
  Future<void> show(AppNotification n) async => shown.add(n);

  @override
  Stream<AppNotification> get received => _received.stream;

  @override
  Stream<NotificationTarget> get opened => _opened.stream;

  @override
  Future<NotificationTarget?> initialTarget() async {
    final t = initial;
    if (!stickyInitial) initial = null;
    return t;
  }
}
