import 'dart:convert';

import 'package:http/http.dart' as http;

/// Tìm bản phim PUBLIC DOMAIN (hết bản quyền, xem miễn phí hợp pháp) trên
/// Internet Archive (archive.org), để phát ngay trong app.
/// Không cần khóa API. Chỉ lấy phim trong bộ "Feature Films" có nhãn public
/// domain và có file MP4.
class InternetArchiveApi {
  InternetArchiveApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _host = 'archive.org';
  static const Duration _timeout = Duration(seconds: 12);
  static const int _rows = 20;

  /// Bản bị chia nhiều phần (1of5, part 1, cd1...): không phát trọn phim được.
  static final RegExp _part = RegExp(
    r'(\d+\s*of\s*\d+|part\s*\d+|\bcd\s*\d+)',
    caseSensitive: false,
  );

  static String _norm(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static int? _year(Object? value) =>
      value == null ? null : int.tryParse('$value'.trim().split('-').first);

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
        if (_norm('${doc['title'] ?? ''}').startsWith(wanted) &&
            (_year(doc['year']) == null ||
                (_year(doc['year'])! - year).abs() <= 1))
          doc,
    ];
  }

  /// File MP4 của trọn phim; null nếu chỉ có bản chia phần hoặc không có MP4.
  static String? videoFile(List<String> names) {
    for (final name in names) {
      if (name.toLowerCase().endsWith('.mp4') && !_part.hasMatch(name)) {
        return name;
      }
    }
    return null;
  }

  /// Link MP4 của phim [title] ([year]), hoặc null nếu không có / mạng lỗi.
  Future<Uri?> findPublicDomainMovie(String title, int year) async {
    try {
      final query =
          'collection:feature_films AND mediatype:movies '
          'AND licenseurl:*publicdomain* AND format:(MPEG4 OR "h.264") '
          'AND title:("${title.replaceAll('"', '')}")';
      final search = Uri.https(_host, '/advancedsearch.php', {
        'q': query,
        'fl[]': ['identifier', 'title', 'year'],
        'sort[]': 'downloads desc',
        'rows': '$_rows',
        'output': 'json',
      });
      final found = await _getJson(search);
      final docs = ((found['response'] as Map?)?['docs'] as List? ?? const [])
          .cast<Map<String, Object?>>();
      for (final doc in candidates(docs, title, year)) {
        final id = '${doc['identifier']}';
        final meta = await _getJson(Uri.https(_host, '/metadata/$id'));
        final names = [
          for (final f in (meta['files'] as List? ?? const []))
            '${(f as Map)['name']}',
        ];
        final file = videoFile(names);
        if (file != null) {
          return Uri.https(_host, '/download/$id/$file');
        }
      }
      return null;
    } catch (_) {
      // Mạng lỗi / dữ liệu lạ: coi như không có bản miễn phí, nút Play vẫn chạy.
      return null;
    }
  }

  Future<Map<String, Object?>> _getJson(Uri uri) async {
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }
    return jsonDecode(response.body) as Map<String, Object?>;
  }
}
