/// Hằng số của chuỗi VietQR (EMVCo / NAPAS). Đổi là app ngân hàng không quét
/// được.
class AppVietQr {
  AppVietQr._();

  // ===== Mã trường (ID) =====
  static const String idPayloadFormat = '00';
  static const String idInitiationMethod = '01';
  static const String idMerchantAccount = '38';
  static const String idCurrency = '53';
  static const String idAmount = '54';
  static const String idCountry = '58';
  static const String idAdditionalData = '62';

  // ===== Trường con =====
  /// Trong tài khoản (38): GUID, người nhận, dịch vụ.
  static const String idGuid = '00';
  static const String idReceiver = '01';
  static const String idService = '02';

  /// Trong người nhận (01): mã ngân hàng (BIN), số tài khoản.
  static const String idBin = '00';
  static const String idAccount = '01';

  /// Trong dữ liệu thêm (62): nội dung chuyển khoản.
  static const String idPurpose = '08';

  // ===== Giá trị cố định =====
  static const String payloadFormatValue = '01';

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
  static const String lengthPad = '0';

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
  static const String crcPad = '0';
}
