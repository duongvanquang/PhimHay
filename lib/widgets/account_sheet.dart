import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/admin/admin_access_cubit.dart';
import '../blocs/auth/auth_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_radius.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../services/auth_failure.dart';
import 'delete_account_button.dart';
import 'editable_avatar.dart';
import '../pages/admin_page.dart';
import 'notification_settings_section.dart';
import 'premium_section.dart';
import 'privacy_policy_link.dart';

/// Bảng trượt từ dưới lên khi bấm ảnh đại diện: tên, email, gỡ quảng cáo,
/// nút Đăng xuất, nút Xóa tài khoản, link Chính sách bảo mật và dòng ghi
/// nguồn TMDB.
class AccountSheet extends StatelessWidget {
  const AccountSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (_) => const AccountSheet(),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final authCubit = context.read<AuthCubit>();
    final navigator = Navigator.of(context);
    try {
      await authCubit.signOut();
      navigator.pop();
    } on AuthFailure catch (e) {
      if (context.mounted) AppMessages.show(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().state.user;
    final displayName = user?.displayName ?? AppStrings.empty;
    final email = user?.email;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.l,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EditableAvatar(),
            const SizedBox(height: AppSpacing.md),
            Text(
              displayName.isNotEmpty ? displayName : AppStrings.guestName,
              style: AppTextStyles.title,
            ),
            if (email != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(email, style: AppTextStyles.secondary),
            ],
            const SizedBox(height: AppSpacing.xl),
            const PremiumSection(),
            const NotificationSettingsSection(),
            // Chủ app (admins/{uid}): vào trang duyệt đơn chuyển khoản.
            BlocBuilder<AdminAccessCubit, AdminAccess>(
              builder: (context, access) => access.isAdmin
                  ? TextButton.icon(
                      onPressed: () => AdminPage.open(context),
                      icon: const Icon(Icons.admin_panel_settings_outlined),
                      label: const Text(
                        AppStrings.admin,
                        style: AppTextStyles.link,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeightSmall,
              child: OutlinedButton.icon(
                onPressed: () => _signOut(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  AppStrings.logout,
                  style: AppTextStyles.button,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const DeleteAccountButton(),
            const SizedBox(height: AppSpacing.md),
            const PrivacyPolicyLink(),
            const Text(
              AppStrings.tmdbCredit,
              style: AppTextStyles.label,
              textAlign: TextAlign.center,
            ),
            const Text(
              AppStrings.tmdbNotice,
              style: AppTextStyles.label,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
