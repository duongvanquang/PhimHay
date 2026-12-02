import '../common/app_firestore.dart';
import '../common/app_limits.dart';
import '../common/app_strings.dart';

/// Đơn chuyển khoản do server (Cloud Function `bankOrderCreate`) tạo.
class BankOrder {
  const BankOrder({
    required this.code,
    required this.amount,
    this.paidTotal = AppLimits.none,
    required this.expires,
    required this.bin,
    required this.account,
    required this.bank,
    required this.owner,
  });

  factory BankOrder.fromMap(Map<Object?, Object?> m) => BankOrder(
    code: m[AppFirestore.code]! as String,
    amount: (m[AppFirestore.amount]! as num).toInt(),
    paidTotal: ((m[AppFirestore.paidTotal] as num?) ?? AppLimits.none).toInt(),
    expires: DateTime.fromMillisecondsSinceEpoch(
      (m[AppFirestore.expires]! as num).toInt(),
    ),
    bin: m[AppFirestore.bin]! as String,
    account: m[AppFirestore.account]! as String,
    bank: (m[AppFirestore.bank] as String?) ?? AppStrings.empty,
    owner: m[AppFirestore.owner]! as String,
  );

  /// Nội dung chuyển khoản: server dùng mã này để nhận ra đơn.
  final String code;

  /// Số tiền (VND).
  final int amount;

  /// Tiền đã nhận cho đơn này (đơn chuyển thiếu được dùng lại để chuyển thêm).
  final int paidTotal;
  final DateTime expires;

  /// Mã ngân hàng NAPAS (6 số), số tài khoản, tên ngân hàng, chủ tài khoản nhận.
  final String bin, account, bank, owner;
}
