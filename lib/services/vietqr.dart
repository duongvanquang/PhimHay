import 'dart:convert';

import '../models/bank_order.dart';

/// Chuỗi VietQR theo chuẩn EMVCo / NAPAS, tạo ngay trên máy (như Lumora).
/// App ngân hàng quét mã này sẽ điền sẵn người nhận, số tiền và nội dung.
String vietQr(BankOrder order) {
  String field(String id, String value) =>
      '$id${value.length.toString().padLeft(2, '0')}$value';
  final receiver = field(
    '01',
    field('00', order.bin) + field('01', order.account),
  );
  final body = [
    field('00', '01'),
    field('01', '12'),
    field(
      '38',
      [field('00', 'A000000727'), receiver, field('02', 'QRIBFTTA')].join(),
    ),
    field('53', '704'),
    field('54', '${order.amount}'),
    field('58', 'VN'),
    field('62', field('08', order.code)),
    '6304',
  ].join();
  return body + crc16(body);
}

/// CRC-16/CCITT-FALSE.
String crc16(String text) {
  var crc = 0xFFFF;
  for (final byte in ascii.encode(text)) {
    crc ^= byte << 8;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x8000) != 0 ? (crc << 1) ^ 0x1021 : crc << 1;
      crc &= 0xFFFF;
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}
