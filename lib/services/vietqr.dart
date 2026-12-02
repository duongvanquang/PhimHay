import 'dart:convert';

import '../common/app_limits.dart';
import '../common/app_vietqr.dart';
import '../models/bank_order.dart';

/// Chuỗi VietQR theo chuẩn EMVCo / NAPAS, tạo ngay trên máy (như Lumora).
/// App ngân hàng quét mã này sẽ điền sẵn người nhận, số tiền và nội dung.
String vietQr(BankOrder order) {
  String field(String id, String value) =>
      id +
      value.length.toString().padLeft(
        AppVietQr.lengthDigits,
        AppVietQr.lengthPad,
      ) +
      value;
  final receiver = field(
    AppVietQr.idReceiver,
    field(AppVietQr.idBin, order.bin) +
        field(AppVietQr.idAccount, order.account),
  );
  final body = [
    field(AppVietQr.idPayloadFormat, AppVietQr.payloadFormatValue),
    field(AppVietQr.idInitiationMethod, AppVietQr.initiationMethodValue),
    field(
      AppVietQr.idMerchantAccount,
      [
        field(AppVietQr.idGuid, AppVietQr.guid),
        receiver,
        field(AppVietQr.idService, AppVietQr.service),
      ].join(),
    ),
    field(AppVietQr.idCurrency, AppVietQr.currencyVnd),
    field(AppVietQr.idAmount, order.amount.toString()),
    field(AppVietQr.idCountry, AppVietQr.countryVn),
    field(AppVietQr.idAdditionalData, field(AppVietQr.idPurpose, order.code)),
    AppVietQr.crcFieldHeader,
  ].join();
  return body + crc16(body);
}

/// CRC-16/CCITT-FALSE.
String crc16(String text) {
  var crc = AppVietQr.crcInit;
  for (final byte in ascii.encode(text)) {
    crc ^= byte << AppVietQr.bitsPerByte;
    for (var i = AppLimits.firstIndex; i < AppVietQr.bitsPerByte; i++) {
      crc = (crc & AppVietQr.crcTopBit) != AppLimits.none
          ? (crc << AppVietQr.crcShift) ^ AppVietQr.crcPolynomial
          : crc << AppVietQr.crcShift;
      crc &= AppVietQr.crcMask;
    }
  }
  return crc
      .toRadixString(AppVietQr.crcRadix)
      .toUpperCase()
      .padLeft(AppVietQr.crcDigits, AppVietQr.crcPad);
}
