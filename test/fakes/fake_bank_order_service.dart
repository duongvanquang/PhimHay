import 'package:flutter_2026/models/bank_order.dart';
import 'package:flutter_2026/services/bank_order_service.dart';

/// Server giả: trả đơn mẫu, hoặc lỗi do test chọn.
class FakeBankOrderService implements BankOrderService {
  FakeBankOrderService({
    this.failWith,
    DateTime? expires,
    this.paidTotal = 0,
    this.serverStatus = 'pending',
    this.statusFails = false,
    this.isManual = false,
  }) : expires = expires ?? DateTime.now().add(const Duration(minutes: 30));

  BankOrderFailure? failWith;
  final DateTime expires;

  /// Tiền đã nhận cho đơn (đơn chuyển thiếu được dùng lại).
  int paidTotal;

  /// Trạng thái server trả khi app bấm "Tôi đã chuyển khoản".
  String serverStatus;
  bool statusFails;

  @override
  final bool isManual;

  int calls = 0;
  int statusCalls = 0;
  String? lastProductId;

  @override
  Future<BankOrder> create(String productId) async {
    calls++;
    lastProductId = productId;
    final failure = failWith;
    if (failure != null) throw BankOrderException(failure);
    return BankOrder(
      code: 'PHMABCD234$calls',
      amount: 49000,
      paidTotal: paidTotal,
      expires: expires,
      bin: '970436',
      account: '0123456789',
      bank: 'Vietcombank',
      owner: 'NGUYEN VAN A',
    );
  }

  @override
  Future<BankOrderStatus> status(String code) async {
    statusCalls++;
    if (statusFails) throw const BankOrderException(BankOrderFailure.unknown);
    return BankOrderStatus(
      status: serverStatus,
      amount: 49000,
      paidTotal: paidTotal,
    );
  }
}
