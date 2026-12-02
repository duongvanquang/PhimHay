import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/bank_checkout/bank_checkout_cubit.dart';
import '../blocs/premium/premium_cubit.dart';
import '../services/bank_order_service.dart';
import '../widgets/bank_checkout_view.dart';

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
      child: const BankCheckoutView(),
    );
  }
}
