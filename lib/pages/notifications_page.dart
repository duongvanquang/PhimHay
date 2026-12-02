import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/notifications/notification_inbox_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_hero_tags.dart';
import '../models/app_notification.dart';
import '../models/movie.dart';
import '../widgets/empty_view.dart';
import 'movie_detail_page.dart';

/// Trang "Thông báo": danh sách thông báo gần đây (mới nhất trước).
/// Mở trang là đánh dấu đã xem hết; các dòng chưa xem lúc mở vẫn có chấm.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  /// Mở trang, dùng chung [NotificationInboxCubit] của app.
  static Future<void> open(BuildContext context) {
    final inbox = context.read<NotificationInboxCubit>();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: inbox, child: const NotificationsPage()),
      ),
    );
  }

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final Set<String> _unreadAtOpen;

  @override
  void initState() {
    super.initState();
    final inbox = context.read<NotificationInboxCubit>();
    _unreadAtOpen = {
      for (final n in inbox.state)
        if (!n.read) n.id,
    };
    inbox.markAllRead();
  }

  void _openMovie(AppNotification n) {
    final id = n.movieId;
    if (id == null) return;
    MovieDetailPage.open(
      context,
      Movie.placeholder(id, mediaType: n.mediaType),
      AppHeroTags.notification(n.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(AppStrings.notifications, style: AppTextStyles.title),
      ),
      body: BlocBuilder<NotificationInboxCubit, List<AppNotification>>(
        builder: (context, list) => list.isEmpty
            ? const EmptyView(
                icon: Icons.notifications_none,
                message: AppStrings.notificationsEmpty,
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                itemCount: list.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: AppSizes.dividerThin),
                itemBuilder: (context, i) {
                  final n = list[i];
                  return ListTile(
                    onTap: n.movieId == null ? null : () => _openMovie(n),
                    leading: Icon(
                      Icons.circle,
                      size: AppSizes.iconXs,
                      color: _unreadAtOpen.contains(n.id)
                          ? AppColors.primary
                          : Colors.transparent,
                    ),
                    title: Text(n.title, style: AppTextStyles.body),
                    subtitle: Text(n.body, style: AppTextStyles.secondary),
                    trailing: Text(
                      AppStrings.timeAgo(n.at, now),
                      style: AppTextStyles.label,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
