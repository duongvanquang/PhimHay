/// Tên khóa lưu trên máy (SharedPreferences).
class AppStorageKeys {
  AppStorageKeys._();

  /// Hộp thư thông báo trong app.
  static const String notificationInbox = 'notification_inbox';

  /// Cài đặt thông báo: phim mới, nhắc ngày ra mắt, đã hỏi quyền chưa.
  static const String notifNewMovies = 'notif_new_movies';
  static const String notifReminders = 'notif_reminders';
  static const String notifAsked = 'notif_asked';

  /// Các nhắc phim ra mắt đã hẹn nhưng chưa tới giờ.
  static const String notifPendingReminders = 'notif_pending_reminders';
}
