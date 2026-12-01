import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/notifications/notification_inbox_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_strings.dart';
import '../models/app_notification.dart';
import '../pages/notifications_page.dart';

/// Chuông 🔔 trên thanh trang chủ: chấm đỏ đếm thông báo chưa xem (quá 9 →
/// "9+"); bấm mở trang Thông báo.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  static const int _maxCount = 9;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationInboxCubit, List<AppNotification>>(
      builder: (context, list) {
        final unread = list.where((n) => !n.read).length;
        return IconButton(
          tooltip: AppStrings.notifications,
          onPressed: () => NotificationsPage.open(context),
          icon: Badge(
            isLabelVisible: unread > 0,
            backgroundColor: AppColors.primary,
            label: Text(unread > _maxCount ? '$_maxCount+' : '$unread'),
            child: Icon(
              unread > 0 ? Icons.notifications : Icons.notifications_none,
              color: AppColors.textPrimary,
            ),
          ),
        );
      },
    );
  }
}
