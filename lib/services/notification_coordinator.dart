import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../blocs/notifications/notification_inbox_cubit.dart';
import '../blocs/notifications/notification_settings_cubit.dart';
import '../common/app_config.dart';
import '../models/app_notification.dart';
import '../models/movie.dart';
import '../models/release_reminder.dart';
import 'notification_service.dart';
import 'release_reminders.dart';

/// Nối mọi phần của thông báo:
/// - "Danh sách của tôi" đổi → hẹn / hủy nhắc phim đã lưu (khi đang bật).
/// - Nhắc đã tới giờ → vào chuông khi mở app (hệ điều hành không báo lại cho
///   app khi nhắc hiện).
/// - Tin đẩy lúc app đang mở → hiện thông báo + vào chuông.
/// - Bấm thông báo → mở phim; chưa vào trang chủ thì giữ chờ tới khi
///   [attachOpener].
class NotificationCoordinator {
  NotificationCoordinator({
    required this._service,
    required this._inbox,
    required this._settings,
    DateTime Function()? clock,
    this._testSoon = AppConfig.notifTestSoon,
    Timer Function(Duration after, void Function() run)? timer,
  }) : _clock = clock ?? DateTime.now,
       _timer = timer ?? Timer.new {
    // Nghe NGAY từ lúc mở app (trước cả trang đăng nhập): không lỡ lần bấm
    // thông báo nào.
    _subs
      ..add(_service.received.listen(_onReceived))
      ..add(_service.opened.listen(_open));
  }

  final Timer Function(Duration after, void Function() run) _timer;
  Timer? _dueTimer;

  /// Thông báo đã mở app lúc khởi động chỉ đọc MỘT lần mỗi lần chạy app
  /// (plugin trả mãi cùng một giá trị; đăng nhập lại không được mở lại).
  bool _initialChecked = false;

  final NotificationService _service;
  final NotificationInboxCubit _inbox;
  final NotificationSettingsCubit _settings;
  final DateTime Function() _clock;

  /// CHỈ ĐỂ THỬ: nhắc hiện sau 1 phút (cả thông báo lẫn chuông) thay vì ngày
  /// ra mắt.
  final bool _testSoon;

  static const String _kPending = 'notif_pending_reminders';

  final List<StreamSubscription<Object?>> _subs = [];
  void Function(NotificationTarget)? _opener;
  NotificationTarget? _waiting;

  Future<void> start() async {
    await refresh();
    if (_initialChecked) return;
    _initialChecked = true;
    final initial = await _service.initialTarget();
    if (initial != null) _open(initial);
  }

  /// Quay lại app: đọc lại chuông (tin nhận lúc chạy nền) + nhắc đã tới giờ,
  /// rồi hẹn đồng hồ để nhắc tới giờ lúc app đang mở cũng vào chuông ngay.
  Future<void> refresh() async {
    await _inbox.load();
    await _moveDueReminders();
    await _armTimer();
  }

  /// Bật / tắt "Nhắc khi phim đã lưu ra mắt". Tắt: hủy ĐÚNG các nhắc đã hẹn
  /// (không xóa thông báo khác). Bật: hẹn lại cho phim đang lưu.
  Future<void> remindersChanged({
    required bool on,
    required List<Movie> saved,
  }) async {
    if (!on) {
      for (final r in await _readPending()) {
        await _service.cancel(r.id);
      }
      await _writePending(const []);
      _dueTimer?.cancel();
      return;
    }
    await _schedule(ReleaseReminders.diff(const [], saved, _clock()).schedule);
  }

  Future<void> onMyListChanged(List<Movie> before, List<Movie> after) async {
    final change = ReleaseReminders.diff(before, after, _clock());
    var pending = await _readPending();
    for (final id in change.cancel) {
      await _service.cancel(id);
      pending = [
        for (final r in pending)
          if (r.id != id) r,
      ];
    }
    await _writePending(pending);
    if (_settings.state.savedReminders) await _schedule(change.schedule);
    await _armTimer();
  }

  Future<void> _schedule(List<ReleaseReminder> planned) async {
    var pending = await _readPending();
    for (final p in planned) {
      final r = _testSoon ? _soon(p) : p;
      await _service.schedule(r);
      pending = [
        for (final old in pending)
          if (old.id != r.id) old,
        r,
      ];
    }
    await _writePending(pending);
    await _armTimer();
  }

  /// Đồng hồ trong app tới nhắc sớm nhất chưa tới giờ.
  Future<void> _armTimer() async {
    _dueTimer?.cancel();
    final now = _clock();
    final upcoming = [
      for (final r in await _readPending())
        if (r.at.isAfter(now)) r.at,
    ]..sort();
    if (upcoming.isEmpty) return;
    _dueTimer = _timer(upcoming.first.difference(now), () async {
      await _moveDueReminders();
      await _armTimer();
    });
  }

  ReleaseReminder _soon(ReleaseReminder r) => ReleaseReminder(
    id: r.id,
    title: r.title,
    body: r.body,
    at: _clock().add(const Duration(minutes: 1)),
    movieId: r.movieId,
    mediaType: r.mediaType,
  );

  void attachOpener(void Function(NotificationTarget) open) {
    _opener = open;
    final waiting = _waiting;
    _waiting = null;
    if (waiting != null) open(waiting);
  }

  void detachOpener() => _opener = null;

  Future<void> dispose() async {
    _dueTimer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
  }

  void _open(NotificationTarget target) {
    final opener = _opener;
    opener == null ? _waiting = target : opener(target);
  }

  Future<void> _onReceived(AppNotification n) async {
    await _inbox.add(n);
    await _service.show(n);
  }

  Future<void> _moveDueReminders() async {
    if (!_settings.state.savedReminders) return;
    final pending = await _readPending();
    final due = ReleaseReminders.due(pending, _clock());
    if (due.isEmpty) return;
    for (final r in due) {
      await _inbox.add(r.toNotification());
    }
    await _writePending([
      for (final r in pending)
        if (!due.contains(r)) r,
    ]);
  }

  static Future<List<ReleaseReminder>> _readPending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPending);
    if (raw == null) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          ReleaseReminder.fromJson((e as Map).cast<String, Object?>()),
      ];
    } on FormatException {
      return [];
    }
  }

  static Future<void> _writePending(List<ReleaseReminder> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kPending,
      jsonEncode([for (final r in list) r.toJson()]),
    );
  }
}
