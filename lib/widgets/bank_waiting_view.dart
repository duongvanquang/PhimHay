import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../blocs/bank_checkout/bank_checkout_state.dart';
import '../common/app_colors.dart';
import '../common/app_radius.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_limits.dart';
import '../models/bank_order.dart';
import '../services/vietqr.dart';
import 'bank_info_line.dart';
import 'notice_banner.dart';
import 'primary_button.dart';

/// Giống màn chờ chuyển khoản của Lumora: mã QR trong khung trắng, số tiền to,
/// đồng hồ đếm ngược, các dòng thông tin có nút chép, ghi chú, nút
/// "Tôi đã chuyển khoản" để hỏi server.
class BankWaitingView extends StatelessWidget {
  const BankWaitingView({
    super.key,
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
              if (state.missing > AppLimits.none)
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
                copy: order.amount.toString(),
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
