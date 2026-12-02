import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../blocs/notifications/notification_inbox_cubit.dart';
import '../blocs/notifications/notification_settings_cubit.dart';
import '../common/app_content_watcher.dart';
import '../common/app_strings.dart';
import '../models/app_notification.dart';
import '../models/media_type.dart';

/// Nguồn dữ liệu được theo dõi để báo "có phim mới" trong chuông 🔔.
enum WatchedSource { nowPlaying, comingSoon, freeClassics, vietFilms }

/// Một phim trong nguồn theo dõi. [id] để so (vd `movie.key` / mã YouTube);
/// [movieId] để bấm dòng thông báo mở trang chi tiết (null → không mở).
class WatchedItem extends Equatable {
  const WatchedItem({
    required this.id,
    this.title,
    this.movieId,
    this.mediaType = MediaType.movie,
  });

  final String id;
  final String? title;
  final int? movieId;
  final MediaType mediaType;

  @override
  List<Object?> get props => [id, title, movieId, mediaType];
}

/// Tự ghi vào chuông khi dữ liệu có phim mới (như app thông thường).
/// So với các mã đã thấy (lưu trên máy): lần đầu chỉ ghi nhớ; lần sau có mã
/// mới → MỘT dòng cho nguồn đó. Chỉ chạy khi "Thông báo phim mới" bật.
class ContentWatcher {
  ContentWatcher({
    required this._inbox,
    required this._settings,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NotificationInboxCubit _inbox;
  final NotificationSettingsCubit _settings;
  final DateTime Function() _clock;

  static String _key(WatchedSource s) => AppContentWatcher.seenKey(s.name);

  Future<void> check(WatchedSource source, List<WatchedItem> items) async {
    if (items.isEmpty) return; // lỗi tải / chưa có dữ liệu: không ghi đè
    final prefs = await SharedPreferences.getInstance();
    final seenList = prefs.getStringList(_key(source));
    final seen = seenList?.toSet() ?? <String>{};
    final fresh = [
      for (final i in items)
        if (!seen.contains(i.id)) i,
    ];
    final firstTime = seenList == null;
    await prefs.setStringList(
      _key(source),
      [
        ...?seenList,
        ...fresh.map((i) => i.id),
      ].reversed.take(AppContentWatcher.keepSeen).toList().reversed.toList(),
    );
    if (firstTime || fresh.isEmpty || !_settings.state.newMovies) return;

    final first = fresh.firstWhere(
      (i) => i.movieId != null,
      orElse: () => fresh.first,
    );
    await _inbox.add(
      AppNotification(
        id: AppContentWatcher.notificationId(
          source.name,
          _clock().millisecondsSinceEpoch,
          fresh.first.id,
        ),
        title: _title(source, fresh.length),
        body: _body(fresh),
        at: _clock(),
        movieId: first.movieId,
        mediaType: first.mediaType,
      ),
    );
  }

  static String _title(WatchedSource source, int count) => switch (source) {
    WatchedSource.nowPlaying => AppStrings.watchNowPlayingTitle(count),
    WatchedSource.comingSoon => AppStrings.watchComingSoonTitle(count),
    WatchedSource.freeClassics => AppStrings.watchFreeClassicsTitle,
    WatchedSource.vietFilms => AppStrings.watchVietFilmsTitle,
  };

  static String _body(List<WatchedItem> fresh) {
    final names = [
      for (final i in fresh)
        if ((i.title ?? AppStrings.empty).isNotEmpty) i.title!,
    ];
    if (names.isEmpty) return AppStrings.watchCountBody(fresh.length);
    final shown = names
        .take(AppContentWatcher.maxNames)
        .join(AppStrings.listSeparator);
    return fresh.length > AppContentWatcher.maxNames
        ? AppContentWatcher.withMore(shown)
        : shown;
  }
}
