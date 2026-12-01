import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../blocs/bank_checkout/bank_checkout_cubit.dart';
import '../blocs/bank_checkout/bank_checkout_state.dart';
import '../blocs/premium/premium_cubit.dart';
import '../blocs/premium/premium_state.dart';
import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_radius.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/bank_order.dart';
import '../services/bank_order_service.dart';
import '../services/vietqr.dart';
import '../widgets/bank_info_line.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/notice_banner.dart';
import '../widgets/primary_button.dart';

/// Trang chuyển khoản VietQR để gỡ quảng cáo (chỉ bản build PHIMHAY_BANK=true).
/// Tiền về → server ghi quyền → [PremiumCubit] báo đã gỡ → trang tự đóng.
class BankCheckoutPage extends StatelessWidget {
  const BankCheckoutPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const BankCheckoutPage()));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => BankCheckoutCubit(ctx.read<BankOrderService>())..start(),
      child: const _BankCheckoutView(),
    );
  }
}

class _BankCheckoutView extends StatefulWidget {
  const _BankCheckoutView();

  @override
  State<_BankCheckoutView> createState() => _BankCheckoutViewState();
}

class _BankCheckoutViewState extends State<_BankCheckoutView> {
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // Cập nhật đồng hồ đếm ngược mỗi giây.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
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
              child: _BankWaitingView(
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

/// Giống màn chờ chuyển khoản của Lumora: mã QR trong khung trắng, số tiền to,
/// đồng hồ đếm ngược, các dòng thông tin có nút chép, ghi chú, nút
/// "Tôi đã chuyển khoản" để hỏi server.
class _BankWaitingView extends StatelessWidget {
  const _BankWaitingView({
    required this.state,
    required this.order,
    required this.expired,
    required this.left,
    required this.onCheck,
    required this.onNewCode,
    required this.manual,
  });

  final BankCheckoutState state;
  final BankOrder order;
  final bool expired;
  final Duration left;
  final VoidCallback onCheck;
  final VoidCallback onNewCode;
  final bool manual;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              if (state.missing > 0)
                NoticeBanner(
                  message: AppStrings.bankUnderpaid(
                    state.paidTotal,
                    state.missing,
                  ),
                  margin: const EdgeInsets.only(bottom: AppSpacing.l),
                ),
              Center(
                child: Container(
                  width: AppSizes.qr,
                  height: AppSizes.qr,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.light,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: QrImageView(
                    data: vietQr(order),
                    semanticsLabel: AppStrings.qrLabel,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Text(
                AppStrings.vnd(order.amount),
                textAlign: TextAlign.center,
                style: AppTextStyles.headline,
              ),
              Text(
                expired
                    ? AppStrings.bankExpired
                    : AppStrings.bankRemaining(left),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySecondary,
              ),
              if (expired) ...[
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  AppStrings.bankExpiredPaidHint,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption,
                ),
              ],
              const SizedBox(height: AppSpacing.l),
              if (order.bank.isNotEmpty)
                BankInfoLine(AppStrings.bankName, order.bank),
              BankInfoLine(AppStrings.bankOwner, order.owner),
              BankInfoLine(
                AppStrings.bankAccount,
                order.account,
                copy: order.account,
                copyTooltip: AppStrings.copyAccount,
              ),
              BankInfoLine(
                AppStrings.bankAmount,
                AppStrings.vnd(order.amount),
                copy: '${order.amount}',
                copyTooltip: AppStrings.copyAmount,
              ),
              BankInfoLine(
                AppStrings.bankContent,
                order.code,
                copy: order.code,
                copyTooltip: AppStrings.copyTransferContent,
                strong: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                manual ? AppStrings.bankManualNote : AppStrings.bankNote,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            children: [
              PrimaryButton(
                label: AppStrings.bankCheck,
                loading: state.checking,
                onPressed: onCheck,
              ),
              if (expired)
                TextButton(
                  onPressed: onNewCode,
                  child: const Text(
                    AppStrings.bankNewCode,
                    style: AppTextStyles.link,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
