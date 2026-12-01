import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/models/bank_order.dart';
import 'package:flutter_2026/services/vietqr.dart';

final _order = BankOrder(
  code: 'PHMABCD2345',
  amount: 49000,
  expires: DateTime(2026, 11, 30, 18),
  bin: '970436',
  account: '0123456789',
  bank: 'Vietcombank',
  owner: 'NGUYEN VAN A',
);

void main() {
  test('CRC-16/CCITT-FALSE đúng giá trị kiểm chuẩn', () {
    expect(crc16('123456789'), '29B1');
  });

  test('Mã VietQR có đủ ngân hàng, số tài khoản, số tiền, nội dung, CRC', () {
    final qr = vietQr(_order);
    expect(qr, startsWith('000201010212'));
    // Ngân hàng nhận (NAPAS): mã BIN + số tài khoản.
    expect(qr, contains('0006970436'));
    expect(qr, contains('01100123456789'));
    expect(qr, contains('0208QRIBFTTA'));
    // Tiền Việt (704), số tiền, Việt Nam.
    expect(qr, contains('5303704'));
    expect(qr, contains('540549000'));
    expect(qr, contains('5802VN'));
    // Nội dung chuyển khoản = mã đơn.
    expect(qr, contains('62150811PHMABCD2345'));
    // 4 ký tự cuối là CRC của phần trước.
    final body = qr.substring(0, qr.length - 4);
    expect(body, endsWith('6304'));
    expect(qr.substring(qr.length - 4), crc16(body));
  });
}
