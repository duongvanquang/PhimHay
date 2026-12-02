import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/bank_checkout/bank_checkout_cubit.dart';
import '../blocs/bank_checkout/bank_checkout_state.dart';
import '../blocs/premium/premium_cubit.dart';
import '../blocs/premium/premium_state.dart';
import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_durations.dart';
import 'bank_waiting_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Nội dung trang chuyển khoản: tạo đơn, chờ tiền về, tự đóng khi đã gỡ
/// quảng cáo.
class BankCheckoutView extends StatefulWidget {
  const BankCheckoutView({super.key});

  @override
  State<BankCheckoutView> createState() => _BankCheckoutViewState();
}

class _BankCheckoutViewState extends State<BankCheckoutView> {
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // Cập nhật đồng hồ đếm ngược mỗi giây.
    _clock = Timer.periodic(AppDurations.countdownTick, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  void _onPaid(BuildContext context) {
    AppMessages.show(context, AppStrings.purchaseSuccess);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PremiumCubit, PremiumState>(
      listenWhen: (before, now) => !before.isPremium && now.isPremium,
      listener: (context, _) => _onPaid(context),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          title: const Text(AppStrings.bankTitle, style: AppTextStyles.title),
        ),
        body: BlocConsumer<BankCheckoutCubit, BankCheckoutState>(
          listenWhen: (_, now) => now.notice != null,
          listener: (context, state) =>
              AppMessages.show(context, state.notice!),
          builder: (context, state) {
            final cubit = context.read<BankCheckoutCubit>();
            final order = state.order;
            if (state.status == BankCheckoutStatus.loading) {
              return const LoadingView();
            }
            if (state.status == BankCheckoutStatus.failed || order == null) {
              return ErrorView(
                message: state.message ?? AppStrings.bankOrderFailed,
                onRetry: cubit.start,
              );
            }
            final now = DateTime.now();
            return SafeArea(
              child: BankWaitingView(
                state: state,
                order: order,
                expired: state.isExpired(now),
                left: order.expires.difference(now),
                onCheck: cubit.check,
                manual: cubit.isManual,
                onNewCode: cubit.start,
              ),
            );
          },
        ),
      ),
    );
  }
}
