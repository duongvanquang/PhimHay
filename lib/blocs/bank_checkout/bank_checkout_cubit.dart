import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/app_config.dart';
import '../../common/app_strings.dart';
import '../../common/app_bank_status.dart';
import '../../services/bank_order_service.dart';
import 'bank_checkout_state.dart';

/// Tạo đơn chuyển khoản cho gói "Gỡ quảng cáo" và hỏi trạng thái khi người
/// dùng bấm "Tôi đã chuyển khoản" (giống Lumora).
/// Khi server nhận đủ tiền, `PremiumCubit` (đang nghe Firestore) tự chuyển sang
/// đã gỡ quảng cáo và trang chuyển khoản đóng lại.
class BankCheckoutCubit extends Cubit<BankCheckoutState> {
  BankCheckoutCubit(this._service) : super(const BankCheckoutState());

  final BankOrderService _service;

  /// Chủ app duyệt tay (hiện ghi chú và thông báo khác với chế độ tự động).
  bool get isManual => _service.isManual;

  /// Tạo đơn (hoặc tạo mã mới khi mã cũ hết hạn / lỗi).
  Future<void> start() async {
    emit(const BankCheckoutState(status: BankCheckoutStatus.loading));
    try {
      final order = await _service.create(AppConfig.removeAdsProductId);
      if (!isClosed) {
        emit(
          BankCheckoutState(
            status: BankCheckoutStatus.ready,
            order: order,
            paidTotal: order.paidTotal,
          ),
        );
      }
    } on BankOrderException catch (e) {
      if (!isClosed) {
        emit(
          BankCheckoutState(
            status: BankCheckoutStatus.failed,
            message: _messageFor(e.failure),
          ),
        );
      }
    }
  }

  /// Người dùng bấm "Tôi đã chuyển khoản": hỏi server tiền đã về chưa.
  Future<void> check() async {
    final order = state.order;
    if (order == null || state.checking) return;
    emit(state.copyWith(checking: true));
    try {
      final status = await _service.status(order.code);
      if (isClosed) return;
      final missing = status.amount - status.paidTotal;
      emit(
        state.copyWith(
          checking: false,
          paidTotal: status.paidTotal,
          notice: switch (status.status) {
            AppBankStatus.paid => AppStrings.bankReceived,
            AppBankStatus.refund => AppStrings.bankRefund,
            AppBankStatus.rejected => AppStrings.bankRejected,
            AppBankStatus.underpaid => AppStrings.bankUnderpaid(
              status.paidTotal,
              missing,
            ),
            _ => isManual ? AppStrings.bankNotApproved : AppStrings.bankNotYet,
          },
        ),
      );
    } on BankOrderException {
      if (!isClosed) {
        emit(
          state.copyWith(checking: false, notice: AppStrings.bankCheckFailed),
        );
      }
    }
  }

  static String _messageFor(BankOrderFailure failure) => switch (failure) {
    BankOrderFailure.alreadyPremium => AppStrings.removeAdsDone,
    BankOrderFailure.notConfigured => AppStrings.bankNotConfigured,
    BankOrderFailure.tooManyOrders => AppStrings.bankTooManyOrders,
    BankOrderFailure.notSignedIn => AppStrings.loginToBuy,
    BankOrderFailure.unknown => AppStrings.bankOrderFailed,
  };
}
