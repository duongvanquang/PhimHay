import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/admin/admin_access_cubit.dart';
import '../blocs/admin/admin_orders_cubit.dart';
import '../blocs/admin/admin_orders_state.dart';
import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/admin_order.dart';
import '../services/admin_repository.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/notice_banner.dart';

/// Trang Quản trị: chủ app xem app ngân hàng rồi duyệt / từ chối đơn chuyển khoản.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const AdminPage()));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => AdminOrdersCubit(
        ctx.read<AdminRepository>(),
        ctx.read<AdminAccessCubit>().state.uid ?? '',
      ),
      child: const _AdminView(),
    );
  }
}

class _AdminView extends StatelessWidget {
  const _AdminView();

  Future<bool> _confirm(
    BuildContext context,
    String text,
    String action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AppColors.surface,
        content: Text(text, style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _approve(BuildContext context, AdminOrder order) async {
    final cubit = context.read<AdminOrdersCubit>();
    if (await _confirm(
      context,
      AppStrings.adminConfirmApprove(order.code, order.amount),
      AppStrings.adminApprove,
    )) {
      await cubit.approve(order);
    }
  }

  Future<void> _reject(BuildContext context, AdminOrder order) async {
    final cubit = context.read<AdminOrdersCubit>();
    if (await _confirm(
      context,
      AppStrings.adminConfirmReject(order.code),
      AppStrings.adminReject,
    )) {
      await cubit.reject(order);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: const Text(AppStrings.adminTitle, style: AppTextStyles.title),
      ),
      body: BlocConsumer<AdminOrdersCubit, AdminOrdersState>(
        listenWhen: (_, now) => now.message != null,
        listener: (context, state) => AppMessages.show(context, state.message!),
        builder: (context, state) {
          if (state.isLoading) return const LoadingView();
          final orders = state.visible;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              const NoticeBanner(message: AppStrings.adminApproveNote),
              const SizedBox(height: AppSpacing.md),
              TextField(
                onChanged: context.read<AdminOrdersCubit>().search,
                style: AppTextStyles.body,
                decoration: const InputDecoration(
                  hintText: AppStrings.adminSearchHint,
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (orders.isEmpty)
                const EmptyView(
                  icon: Icons.inbox_outlined,
                  message: AppStrings.adminEmpty,
                )
              else
                for (final order in orders)
                  _OrderTile(
                    order: order,
                    busy: state.busyCode == order.code,
                    onApprove: () => _approve(context, order),
                    onReject: () => _reject(context, order),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({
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
              '${AppStrings.vnd(order.amount)}  •  ${AppStrings.shortTime(order.createdAt)}',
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
                          child: CircularProgressIndicator(strokeWidth: 2),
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
