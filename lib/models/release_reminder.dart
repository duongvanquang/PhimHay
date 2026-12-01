import 'package:equatable/equatable.dart';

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
    id: 'reminder-$id-${at.toIso8601String().substring(0, 10)}',
    title: title,
    body: body,
    at: at,
    movieId: movieId,
    mediaType: mediaType,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'at': at.toIso8601String(),
    'movieId': movieId,
    'mediaType': mediaType.path,
  };

  factory ReleaseReminder.fromJson(Map<String, Object?> json) =>
      ReleaseReminder(
        id: (json['id'] as num).toInt(),
        title: '${json['title'] ?? ''}',
        body: '${json['body'] ?? ''}',
        at: DateTime.parse('${json['at']}'),
        movieId: (json['movieId'] as num).toInt(),
        mediaType: MediaType.fromName(json['mediaType'] as String?),
      );

  @override
  List<Object?> get props => [id, title, body, at, movieId, mediaType];
}
