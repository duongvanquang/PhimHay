import 'http_status_code.dart';
import 'app_json_keys.dart';
import 'app_symbols.dart';

/// Internet Archive (archive.org): máy chủ, đường dẫn, tham số tìm kiếm và
/// khóa JSON để tìm phim public domain. Giá trị là giao thức của archive.org.
class AppInternetArchive {
  AppInternetArchive._();

  // ===== Máy chủ và đường dẫn =====
  static const String host = 'archive.org';
  static const String searchPath = '/advancedsearch.php';

  /// "/metadata/{id}"
  static String metadataPath(String id) => '/metadata/$id';

  /// "/download/{id}/{file}"
  static String downloadPath(String id, String file) => '/download/$id/$file';

  /// Thời gian tối đa chờ một lượt gọi archive.org.
  static const Duration timeout = Duration(seconds: 12);

  /// Mã HTTP coi là thành công (khác mã này thì coi như lỗi).
  static const int httpOk = HttpStatusCode.okStart;

  // ===== Giới hạn =====
  /// Số kết quả tìm kiếm mỗi lượt.
  static const int rows = 20;

  /// Năm phim lệch tối đa so với năm cần tìm.
  static const int maxYearDifference = 1;

  // ===== Tìm kiếm =====
  static const String paramQuery = 'q';
  static const String paramFields = 'fl[]';
  static const String paramSort = 'sort[]';
  static const String paramRows = 'rows';
  static const String paramOutput = 'output';

  static const List<String> fields = [keyIdentifier, keyTitle, keyYear];
  static const String sortByDownloads = 'downloads desc';
  static const String outputJson = AppJsonKeys.json;

  /// Dấu nháy kép bị bỏ khỏi tên phim trước khi đưa vào câu truy vấn.
  static const String quote = '"';

  /// Chỉ lấy phim trong bộ "Feature Films", nhãn public domain, có MP4.
  static String query(String title) =>
      'collection:feature_films AND mediatype:movies '
      'AND licenseurl:*publicdomain* AND format:(MPEG4 OR "h.264") '
      'AND title:("$title")';

  // ===== Nhận diện file và tên =====
  /// Bản bị chia nhiều phần (1of5, part 1, cd1...): không phát trọn phim được.
  static const String partPattern = r'(\d+\s*of\s*\d+|part\s*\d+|\bcd\s*\d+)';

  /// Ký tự bị bỏ khi so tên phim (giữ lại chữ thường a-z và số).
  static const String nonAlphanumericPattern = r'[^a-z0-9]';

  static const String videoExtension = '.mp4';

  /// Ngăn cách phần năm trong ngày tháng ("1950-01-01").
  static const String yearSeparator = AppSymbols.dash;

  // ===== Khóa JSON =====
  static const String keyResponse = 'response';
  static const String keyDocs = 'docs';
  static const String keyIdentifier = 'identifier';
  static const String keyTitle = AppJsonKeys.title;
  static const String keyYear = AppJsonKeys.year;
  static const String keyFiles = 'files';
  static const String keyName = AppJsonKeys.name;
}
