import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/premium/premium_cubit.dart';
import '../blocs/premium/premium_state.dart';
import '../common/app_colors.dart';
import '../common/app_config.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../pages/bank_checkout_page.dart';
import 'primary_button.dart';

/// Phần "Gỡ quảng cáo" trong bảng tài khoản: nút mua kèm giá, nút khôi phục,
/// hoặc dòng cảm ơn nếu đã mua. Thông báo kết quả hiện ngay bên dưới.
/// [bankTransfer] = true (bản APK ngoài store): nút mua mở trang chuyển khoản VietQR.
class PremiumSection extends StatelessWidget {
  const PremiumSection({super.key, this.bankTransfer = AppConfig.bankTransfer});

  final bool bankTransfer;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PremiumCubit, PremiumState>(
      builder: (context, state) {
        if (state.isPremium) {
          return const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified, color: AppColors.primary),
              SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  AppStrings.removeAdsDone,
                  style: AppTextStyles.bodyStrong,
                ),
              ),
            ],
          );
        }

        final cubit = context.read<PremiumCubit>();
        final price = bankTransfer
            ? AppStrings.vnd(AppConfig.removeAdsBankPrice)
            : state.price;
        final message = state.message;
        return Column(
          children: [
            PrimaryButton(
              label: price == null
                  ? AppStrings.removeAds
                  : AppStrings.removeAdsFor(price),
              onPressed: !state.canBuy
                  ? null
                  : bankTransfer
                  ? () => BankCheckoutPage.open(context)
                  : cubit.buy,
              loading: state.isBusy,
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(AppStrings.removeAdsNote, style: AppTextStyles.label),
            // Chuyển khoản không có "khôi phục": quyền nằm sẵn trên tài khoản.
            if (!bankTransfer)
              TextButton(
                onPressed: state.isBusy ? null : cubit.restore,
                child: const Text(
                  AppStrings.restorePurchases,
                  style: AppTextStyles.link,
                ),
              ),
            if (message != null)
              Text(
                message,
                style: AppTextStyles.secondary,
                textAlign: TextAlign.center,
              ),
          ],
        );
      },
    );
  }
}
