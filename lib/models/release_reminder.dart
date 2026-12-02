import 'package:equatable/equatable.dart';

import '../common/app_notification_keys.dart';
import '../common/app_strings.dart';
import '../common/app_dates.dart';
import 'app_notification.dart';
import 'media_type.dart';

/// Nhắc phim đã lưu ra mắt: hiện thông báo [title] / [body] lúc [at].
/// [id] là mã thông báo trên máy (cố định theo phim để hủy / hẹn lại).
class ReleaseReminder extends Equatable {
  const ReleaseReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    required this.movieId,
    required this.mediaType,
  });

  final int id;
  final String title;
  final String body;
  final DateTime at;
  final int movieId;
  final MediaType mediaType;

  /// Dòng tương ứng trong chuông 🔔 (mã theo phim + ngày để không ghi trùng).
  AppNotification toNotification() => AppNotification(
    id: AppNotificationKeys.reminderId(id, AppDates.isoDay(at)),
    title: title,
    body: body,
    at: at,
    movieId: movieId,
    mediaType: mediaType,
  );

  Map<String, Object?> toJson() => {
    AppNotificationKeys.id: id,
    AppNotificationKeys.title: title,
    AppNotificationKeys.body: body,
    AppNotificationKeys.at: at.toIso8601String(),
    AppNotificationKeys.movieId: movieId,
    AppNotificationKeys.mediaType: mediaType.path,
  };

  factory ReleaseReminder.fromJson(Map<String, Object?> json) =>
      ReleaseReminder(
        id: (json[AppNotificationKeys.id] as num).toInt(),
        title: (json[AppNotificationKeys.title] ?? AppStrings.empty).toString(),
        body: (json[AppNotificationKeys.body] ?? AppStrings.empty).toString(),
        at: DateTime.parse(json[AppNotificationKeys.at].toString()),
        movieId: (json[AppNotificationKeys.movieId] as num).toInt(),
        mediaType: MediaType.fromName(
          json[AppNotificationKeys.mediaType] as String?,
        ),
      );

  @override
  List<Object?> get props => [id, title, body, at, movieId, mediaType];
}
