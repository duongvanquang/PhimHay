import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/notifications/notification_settings_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/notification_settings.dart';

/// Mục "Thông báo" trong bảng tài khoản: hai công tắc bật / tắt.
class NotificationSettingsSection extends StatelessWidget {
  const NotificationSettingsSection({super.key});

  /// Bật mà quyền bị chặn (hệ thống không hỏi lại nữa) → hướng dẫn mở Cài
  /// đặt của máy.
  static Future<void> _toggle(BuildContext context, Future<bool> done) async {
    if (!await done && context.mounted) {
      AppMessages.show(context, AppStrings.notificationsBlocked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationSettingsCubit>();
    // Material trong suốt: công tắc dùng được cả khi không nằm trong Scaffold.
    return BlocBuilder<NotificationSettingsCubit, NotificationSettings>(
      builder: (context, s) => Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primary,
              value: s.newMovies,
              onChanged: (on) => _toggle(context, cubit.setNewMovies(on)),
              title: const Text(
                AppStrings.settingNewMovies,
                style: AppTextStyles.body,
              ),
              subtitle: const Text(
                AppStrings.settingNewMoviesHint,
                style: AppTextStyles.label,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primary,
              value: s.savedReminders,
              onChanged: (on) => _toggle(context, cubit.setSavedReminders(on)),
              title: const Text(
                AppStrings.settingReminders,
                style: AppTextStyles.body,
              ),
              subtitle: const Text(
                AppStrings.settingRemindersHint,
                style: AppTextStyles.label,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
