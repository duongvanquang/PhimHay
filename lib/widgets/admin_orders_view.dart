import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/admin/admin_orders_cubit.dart';
import '../blocs/admin/admin_orders_state.dart';
import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/admin_order.dart';
import 'admin_order_tile.dart';
import 'empty_view.dart';
import 'loading_view.dart';
import 'notice_banner.dart';

/// Danh sách đơn chuyển khoản chờ duyệt: tìm, duyệt, từ chối (có hỏi lại).
class AdminOrdersView extends StatelessWidget {
  const AdminOrdersView({super.key});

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
                  AdminOrderTile(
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
