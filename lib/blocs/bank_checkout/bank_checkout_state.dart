import 'package:equatable/equatable.dart';

import '../../models/bank_order.dart';
import '../../common/app_limits.dart';

enum BankCheckoutStatus { loading, ready, failed }

/// Trang chuyển khoản: đơn hiện tại hoặc lỗi.
class BankCheckoutState extends Equatable {
  const BankCheckoutState({
    this.status = BankCheckoutStatus.loading,
    this.order,
    this.message,
    this.paidTotal = AppLimits.none,
    this.checking = false,
    this.notice,
  });

  final BankCheckoutStatus status;
  final BankOrder? order;

  /// Lỗi khi tạo đơn (hiện thay cho mã QR).
  final String? message;

  /// Tiền server đã nhận cho đơn này (chuyển thiếu thì > 0).
  final int paidTotal;

  /// Đang hỏi server sau khi bấm "Tôi đã chuyển khoản".
  final bool checking;

  /// Thông báo một lần (SnackBar) sau khi hỏi server.
  final String? notice;

  /// Còn thiếu bao nhiêu (0 = chưa nhận gì hoặc đã đủ).
  int get missing {
    final order = this.order;
    if (order == null ||
        paidTotal <= AppLimits.none ||
        paidTotal >= order.amount) {
      return AppLimits.none;
    }
    return order.amount - paidTotal;
  }

  /// Mã đã quá hạn (server không nhận đơn này nữa, cần tạo mã mới).
  bool isExpired(DateTime now) {
    final order = this.order;
    return order != null && !now.isBefore(order.expires);
  }

  BankCheckoutState copyWith({
    int? paidTotal,
    bool? checking,
    String? notice,
  }) => BankCheckoutState(
    status: status,
    order: order,
    message: message,
    paidTotal: paidTotal ?? this.paidTotal,
    checking: checking ?? this.checking,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    order?.code,
    message,
    paidTotal,
    checking,
    notice,
  ];
}
