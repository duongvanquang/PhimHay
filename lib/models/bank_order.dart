/// Đơn chuyển khoản do server (Cloud Function `bankOrderCreate`) tạo.
class BankOrder {
  const BankOrder({
    required this.code,
    required this.amount,
    this.paidTotal = 0,
    required this.expires,
    required this.bin,
    required this.account,
    required this.bank,
    required this.owner,
  });

  factory BankOrder.fromMap(Map<Object?, Object?> m) => BankOrder(
    code: m['code']! as String,
    amount: (m['amount']! as num).toInt(),
    paidTotal: ((m['paidTotal'] as num?) ?? 0).toInt(),
    expires: DateTime.fromMillisecondsSinceEpoch(
      (m['expires']! as num).toInt(),
    ),
    bin: m['bin']! as String,
    account: m['account']! as String,
    bank: (m['bank'] as String?) ?? '',
    owner: m['owner']! as String,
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
