import 'app_symbols.dart';

/// Hằng số của chuỗi VietQR (EMVCo / NAPAS). Đổi là app ngân hàng không quét
/// được.
class AppVietQr {
  AppVietQr._();

  /// Mã "00" / "01" lặp lại ở nhiều trường VietQR (EMV): khai báo một lần.
  static const String _code00 = '00';
  static const String _code01 = '01';

  // ===== Mã trường (ID) =====
  static const String idPayloadFormat = _code00;
  static const String idInitiationMethod = _code01;
  static const String idMerchantAccount = '38';
  static const String idCurrency = '53';
  static const String idAmount = '54';
  static const String idCountry = '58';
  static const String idAdditionalData = '62';

  // ===== Trường con =====
  /// Trong tài khoản (38): GUID, người nhận, dịch vụ.
  static const String idGuid = _code00;
  static const String idReceiver = _code01;
  static const String idService = '02';

  /// Trong người nhận (01): mã ngân hàng (BIN), số tài khoản.
  static const String idBin = _code00;
  static const String idAccount = _code01;

  /// Trong dữ liệu thêm (62): nội dung chuyển khoản.
  static const String idPurpose = '08';

  // ===== Giá trị cố định =====
  static const String payloadFormatValue = _code01;

  /// Mã tĩnh "12" = mã dùng nhiều lần (động là "11").
  static const String initiationMethodValue = '12';
  static const String guid = 'A000000727';
  static const String service = 'QRIBFTTA';

  /// 704 = VND.
  static const String currencyVnd = '704';
  static const String countryVn = 'VN';

  // ===== Độ dài trường =====
  /// Độ dài viết bằng 2 chữ số, đệm số 0 bên trái.
  static const int lengthDigits = 2;
  static const String lengthPad = AppSymbols.zero;

  // ===== CRC-16/CCITT-FALSE =====
  /// "63" + "04": mã trường CRC + độ dài 4 ký tự, đứng cuối trước khi tính CRC.
  static const String crcFieldHeader = '6304';
  static const int crcInit = 0xFFFF;
  static const int crcMask = 0xFFFF;
  static const int crcTopBit = 0x8000;
  static const int crcPolynomial = 0x1021;
  static const int bitsPerByte = 8;

  /// Mỗi vòng CRC dịch trái một bit.
  static const int crcShift = 1;
  static const int crcRadix = 16;
  static const int crcDigits = 4;
  static const String crcPad = AppSymbols.zero;
}
