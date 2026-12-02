import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_sizes.dart';
import '../models/admin_order.dart';

/// Một đơn chuyển khoản chờ duyệt: mã, email, số tiền, giờ; nút Duyệt / Từ chối.
class AdminOrderTile extends StatelessWidget {
  const AdminOrderTile({
    super.key,
    required this.order,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final AdminOrder order;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.code,
              style: AppTextStyles.title.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(order.email, style: AppTextStyles.body),
            Text(
              [
                AppStrings.vnd(order.amount),
                AppStrings.shortTime(order.createdAt),
              ].join(AppStrings.metaSeparator),
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: busy ? null : onReject,
                  child: const Text(
                    AppStrings.adminReject,
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: busy ? null : onApprove,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: busy
                      ? const SizedBox.square(
                          dimension: AppSpacing.l,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.loaderStrokeThin,
                          ),
                        )
                      : const Text(AppStrings.adminApprove),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
