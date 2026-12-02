import 'dart:convert';

import 'package:http/http.dart' as http;

import '../common/app_internet_archive.dart';
import '../common/app_strings.dart';

/// Tìm bản phim PUBLIC DOMAIN (hết bản quyền, xem miễn phí hợp pháp) trên
/// Internet Archive (archive.org), để phát ngay trong app.
/// Không cần khóa API. Chỉ lấy phim trong bộ "Feature Films" có nhãn public
/// domain và có file MP4.
class InternetArchiveApi {
  InternetArchiveApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Bản bị chia nhiều phần (1of5, part 1, cd1...): không phát trọn phim được.
  static final RegExp _part = RegExp(
    AppInternetArchive.partPattern,
    caseSensitive: false,
  );

  static String _norm(String text) => text.toLowerCase().replaceAll(
    RegExp(AppInternetArchive.nonAlphanumericPattern),
    AppStrings.empty,
  );

  static int? _year(Object? value) => value == null
      ? null
      : int.tryParse(
          value.toString().trim().split(AppInternetArchive.yearSeparator).first,
        );

  /// Kết quả tìm khớp phim: tên bắt đầu bằng [title] (bỏ dấu câu, hoa thường)
  /// và năm lệch tối đa 1 (hoặc không ghi năm). Giữ thứ tự (lượt tải giảm dần).
  static List<Map<String, Object?>> candidates(
    List<Map<String, Object?>> docs,
    String title,
    int year,
  ) {
    final wanted = _norm(title);
    if (wanted.isEmpty) return const [];
    return [
      for (final doc in docs)
        if (_norm(
              (doc[AppInternetArchive.keyTitle] ?? AppStrings.empty).toString(),
            ).startsWith(wanted) &&
            (_year(doc[AppInternetArchive.keyYear]) == null ||
                (_year(doc[AppInternetArchive.keyYear])! - year).abs() <=
                    AppInternetArchive.maxYearDifference))
          doc,
    ];
  }

  /// File MP4 của trọn phim; null nếu chỉ có bản chia phần hoặc không có MP4.
  static String? videoFile(List<String> names) {
    for (final name in names) {
      if (name.toLowerCase().endsWith(AppInternetArchive.videoExtension) &&
          !_part.hasMatch(name)) {
        return name;
      }
    }
    return null;
  }

  /// Link MP4 của phim [title] ([year]), hoặc null nếu không có / mạng lỗi.
  Future<Uri?> findPublicDomainMovie(String title, int year) async {
    try {
      final search = Uri.https(
        AppInternetArchive.host,
        AppInternetArchive.searchPath,
        {
          AppInternetArchive.paramQuery: AppInternetArchive.query(
            title.replaceAll(AppInternetArchive.quote, AppStrings.empty),
          ),
          AppInternetArchive.paramFields: AppInternetArchive.fields,
          AppInternetArchive.paramSort: AppInternetArchive.sortByDownloads,
          AppInternetArchive.paramRows: AppInternetArchive.rows.toString(),
          AppInternetArchive.paramOutput: AppInternetArchive.outputJson,
        },
      );
      final found = await _getJson(search);
      final docs =
          ((found[AppInternetArchive.keyResponse]
                          as Map?)?[AppInternetArchive.keyDocs]
                      as List? ??
                  const [])
              .cast<Map<String, Object?>>();
      for (final doc in candidates(docs, title, year)) {
        final id = doc[AppInternetArchive.keyIdentifier].toString();
        final meta = await _getJson(
          Uri.https(
            AppInternetArchive.host,
            AppInternetArchive.metadataPath(id),
          ),
        );
        final names = [
          for (final f
              in (meta[AppInternetArchive.keyFiles] as List? ?? const []))
            (f as Map)[AppInternetArchive.keyName].toString(),
        ];
        final file = videoFile(names);
        if (file != null) {
          return Uri.https(
            AppInternetArchive.host,
            AppInternetArchive.downloadPath(id, file),
          );
        }
      }
      return null;
    } catch (_) {
      // Mạng lỗi / dữ liệu lạ: coi như không có bản miễn phí, nút Play vẫn chạy.
      return null;
    }
  }

  Future<Map<String, Object?>> _getJson(Uri uri) async {
    final response = await _client.get(uri).timeout(AppInternetArchive.timeout);
    if (response.statusCode != AppInternetArchive.httpOk) {
      throw http.ClientException(
        AppStrings.httpError(response.statusCode),
        uri,
      );
    }
    return jsonDecode(response.body) as Map<String, Object?>;
  }
}
