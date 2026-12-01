import '../common/app_config.dart';
import '../common/app_strings.dart';
import '../models/media_type.dart';
import '../models/movie.dart';
import '../models/release_reminder.dart';

/// Quyết định nhắc phim đã lưu (thuần, không đụng hệ điều hành):
/// nhắc lúc [AppConfig.reminderHour] giờ máy NGÀY RA MẮT, chỉ khi ngày đó sau
/// hôm nay.
class ReleaseReminders {
  ReleaseReminders._();

  /// Phim bộ cộng thêm để không trùng mã với phim lẻ cùng số.
  static const int _tvOffset = 1000000000;

  /// Mã thông báo cố định theo phim (vừa số nguyên 32 bit).
  static int idFor(Movie movie) =>
      movie.mediaType == MediaType.tv ? _tvOffset + movie.id : movie.id;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Nhắc cho [movie], hoặc null nếu không rõ ngày / đã ra / ra hôm nay.
  static ReleaseReminder? plan(Movie movie, DateTime now) {
    final release = movie.releaseDate;
    if (release == null) return null;
    final day = _day(release);
    if (!day.isAfter(_day(now))) return null;
    final isTv = movie.mediaType == MediaType.tv;
    return ReleaseReminder(
      id: idFor(movie),
      title: AppStrings.reminderTitle,
      body: isTv
          ? AppStrings.reminderTvBody(movie.title)
          : AppStrings.reminderMovieBody(movie.title),
      at: DateTime(day.year, day.month, day.day, AppConfig.reminderHour),
      movieId: movie.id,
      mediaType: movie.mediaType,
    );
  }

  /// Danh sách đã lưu đổi từ [before] sang [after]: hẹn phim mới lưu (nếu cần
  /// nhắc), hủy nhắc phim vừa bỏ lưu.
  static ({List<ReleaseReminder> schedule, List<int> cancel}) diff(
    List<Movie> before,
    List<Movie> after,
    DateTime now,
  ) {
    final beforeKeys = {for (final m in before) m.key};
    final afterKeys = {for (final m in after) m.key};
    return (
      schedule: [
        for (final m in after)
          if (!beforeKeys.contains(m.key)) ?plan(m, now),
      ],
      cancel: [
        for (final m in before)
          if (!afterKeys.contains(m.key)) idFor(m),
      ],
    );
  }

  /// Các nhắc đã tới giờ (để chuyển vào chuông khi mở app).
  static List<ReleaseReminder> due(
    List<ReleaseReminder> pending,
    DateTime now,
  ) => [
    for (final r in pending)
      if (!r.at.isAfter(now)) r,
  ];
}
