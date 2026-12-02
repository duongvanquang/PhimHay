import 'package:equatable/equatable.dart';

import '../common/app_notification_keys.dart';
import '../common/app_strings.dart';
import 'media_type.dart';

/// Một thông báo trong chuông 🔔: tin đẩy đã nhận hoặc nhắc phim đã lưu.
/// Có [movieId] thì bấm vào mở trang chi tiết phim đó.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    this.movieId,
    this.mediaType = MediaType.movie,
    this.read = false,
  });

  /// Mã duy nhất (mã tin đẩy / mã nhắc) để không ghi trùng.
  final String id;
  final String title;
  final String body;
  final DateTime at;
  final int? movieId;
  final MediaType mediaType;
  final bool read;

  AppNotification asRead() => AppNotification(
    id: id,
    title: title,
    body: body,
    at: at,
    movieId: movieId,
    mediaType: mediaType,
    read: true,
  );

  Map<String, Object?> toJson() => {
    AppNotificationKeys.id: id,
    AppNotificationKeys.title: title,
    AppNotificationKeys.body: body,
    AppNotificationKeys.at: at.toIso8601String(),
    AppNotificationKeys.movieId: movieId,
    AppNotificationKeys.mediaType: mediaType.path,
    AppNotificationKeys.read: read,
  };

  factory AppNotification.fromJson(Map<String, Object?> json) =>
      AppNotification(
        id: json[AppNotificationKeys.id].toString(),
        title: (json[AppNotificationKeys.title] ?? AppStrings.empty).toString(),
        body: (json[AppNotificationKeys.body] ?? AppStrings.empty).toString(),
        at:
            DateTime.tryParse(json[AppNotificationKeys.at].toString()) ??
            DateTime(AppNotificationKeys.fallbackYear),
        movieId: (json[AppNotificationKeys.movieId] as num?)?.toInt(),
        mediaType: MediaType.fromName(
          json[AppNotificationKeys.mediaType] as String?,
        ),
        read: json[AppNotificationKeys.read] == true,
      );

  @override
  List<Object?> get props => [id, title, body, at, movieId, mediaType, read];
}
