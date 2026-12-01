import 'package:equatable/equatable.dart';

/// Cài đặt thông báo của máy này.
/// [newMovies]: nhận tin đẩy phim mới. [savedReminders]: nhắc phim đã lưu ra
/// mắt. [asked]: đã hỏi quyền lần đầu (không tự hỏi lại).
class NotificationSettings extends Equatable {
  const NotificationSettings({
    this.newMovies = false,
    this.savedReminders = false,
    this.asked = false,
  });

  final bool newMovies;
  final bool savedReminders;
  final bool asked;

  NotificationSettings copyWith({
    bool? newMovies,
    bool? savedReminders,
    bool? asked,
  }) => NotificationSettings(
    newMovies: newMovies ?? this.newMovies,
    savedReminders: savedReminders ?? this.savedReminders,
    asked: asked ?? this.asked,
  );

  @override
  List<Object?> get props => [newMovies, savedReminders, asked];
}
