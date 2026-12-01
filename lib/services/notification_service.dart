import 'package:equatable/equatable.dart';

import '../models/app_notification.dart';
import '../models/media_type.dart';
import '../models/release_reminder.dart';

/// Phim cần mở khi người dùng bấm vào một thông báo.
class NotificationTarget extends Equatable {
  const NotificationTarget({
    required this.movieId,
    this.mediaType = MediaType.movie,
  });

  final int movieId;
  final MediaType mediaType;

  @override
  List<Object?> get props => [movieId, mediaType];
}

/// Mọi thứ về thông báo mà app cần từ hệ điều hành / Firebase. Bản thật:
/// `FirebaseNotificationService`; test dùng bản giả.
abstract class NotificationService {
  /// Hỏi quyền hiện thông báo (hộp hỏi của hệ thống). true = cho phép.
  Future<bool> requestPermission();

  /// Bật / tắt nhận tin đẩy phim mới (chủ đề phim miễn phí + phim ra rạp).
  Future<void> setTopicsEnabled(bool on);

  /// Hẹn / hủy nhắc phim đã lưu (thông báo hẹn giờ trên máy).
  Future<void> schedule(ReleaseReminder r);
  Future<void> cancel(int id);
  Future<void> cancelAll();

  /// Hiện ngay một thông báo (tin đẩy tới lúc app đang mở).
  Future<void> show(AppNotification n);

  /// Tin đẩy nhận được khi app đang mở / chạy nền.
  Stream<AppNotification> get received;

  /// Người dùng bấm vào thông báo (app đang mở hoặc chạy nền).
  Stream<NotificationTarget> get opened;

  /// Thông báo đã mở app khi app đang tắt hẳn (đọc một lần).
  Future<NotificationTarget?> initialTarget();
}
