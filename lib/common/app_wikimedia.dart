import 'http_status_code.dart';
import 'app_json_keys.dart';

/// Wikidata + Wikimedia Commons: máy chủ, tham số và khóa JSON để tìm phim
/// public domain theo mã TMDB. Giá trị là giao thức của Wikimedia, không đổi.
class AppWikimedia {
  AppWikimedia._();

  // ===== Máy chủ và đường dẫn =====
  static const String wikidataHost = 'www.wikidata.org';
  static const String commonsHost = 'commons.wikimedia.org';
  static const String apiPath = '/w/api.php';

  /// Thời gian tối đa chờ một lượt gọi Wikimedia.
  static const Duration timeout = Duration(seconds: 12);

  /// Mã HTTP coi là thành công (khác mã này thì coi như lỗi).
  static const int httpOk = HttpStatusCode.okStart;

  /// Tên header khai báo ứng dụng (Wikimedia yêu cầu).
  static const String headerUserAgent = 'User-Agent';

  // ===== Giới hạn =====
  /// Video ngắn hơn mức này (giây) là trailer / trích đoạn, không phải trọn
  /// phim: 40 phút.
  static const int minFilmSeconds = 40 * 60;

  /// Chưa biết thời lượng video.
  static const double noDuration = 0.0;

  // ===== Giấy phép và bản phát =====
  /// Nhãn giấy phép Commons cho phép phát tự do, không cần ghi tên tác giả.
  static const Set<String> freeLicenses = {'pd', 'cc0'};

  /// Bản chuyển đổi Commons tạo sẵn mà iPhone / Android đều phát được.
  static const String playableSuffix = '.mpeg4.mov';

  // ===== Tham số truy vấn (tên) =====
  static const String paramAction = 'action';
  static const String paramList = 'list';
  static const String paramSearch = 'srsearch';
  static const String paramSearchLimit = 'srlimit';
  static const String paramIds = 'ids';
  static const String paramProps = 'props';
  static const String paramTitles = 'titles';
  static const String paramProp = 'prop';
  static const String paramVideoInfoProps = 'viprop';
  static const String paramMetadataFilter = 'viextmetadatafilter';
  static const String paramFormatVersion = 'formatversion';
  static const String paramFormat = 'format';
  static const String paramOrigin = 'origin';

  // ===== Tham số truy vấn (giá trị) =====
  static const String actionQuery = AppJsonKeys.query;
  static const String actionGetEntities = 'wbgetentities';
  static const String listSearch = AppJsonKeys.search;
  static const String searchLimitOne = '1';
  static const String propClaims = 'claims';
  static const String propVideoInfo = 'videoinfo';
  static const String videoInfoProps = 'size|derivatives|extmetadata';
  static const String metadataFilterLicense = 'License';
  static const String formatVersion2 = '2';
  static const String formatJson = AppJsonKeys.json;
  static const String originAny = '*';

  /// Tìm phim Wikidata mang mã TMDB (thuộc tính P4947).
  static String tmdbStatement(int tmdbId) => 'haswbstatement:P4947=$tmdbId';

  /// Thuộc tính P10 của Wikidata: các file video của phim.
  static const String videoProperty = 'P10';

  // ===== Tiêu đề file Commons =====
  static const String titleSeparator = '|';

  /// "File:Tên.webm"
  static String fileTitle(String file) => 'File:$file';

  // ===== Khóa JSON =====
  static const String keyQuery = AppJsonKeys.query;
  static const String keySearch = AppJsonKeys.search;
  static const String keyTitle = AppJsonKeys.title;
  static const String keyEntities = 'entities';
  static const String keyClaims = propClaims;
  static const String keyMainSnak = 'mainsnak';
  static const String keyDataValue = 'datavalue';
  static const String keyValue = AppJsonKeys.value;
  static const String keyPages = 'pages';
  static const String keyVideoInfo = propVideoInfo;
  static const String keyDuration = 'duration';
  static const String keyExtMetadata = 'extmetadata';
  static const String keyLicense = metadataFilterLicense;
  static const String keyDerivatives = 'derivatives';
  static const String keyTranscodeKey = 'transcodekey';
  static const String keySrc = 'src';
}
