import 'dart:convert';

import 'package:http/http.dart' as http;

import '../common/app_config.dart';

/// Tìm phim PUBLIC DOMAIN trên Wikimedia Commons theo mã TMDB, để phát ngay
/// trong app. Không cần khóa API.
///
/// 1. Wikidata: tìm phim mang mã TMDB (thuộc tính P4947).
/// 2. Wikidata: lấy các file video của phim (thuộc tính P10).
/// 3. Commons: chọn file trọn phim, có nhãn public domain, có bản .mov
///    (file gốc là WebM, iPhone không phát được; Commons có sẵn bản chuyển đổi).
class WikimediaCommonsApi {
  WikimediaCommonsApi({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const String _wikidata = 'www.wikidata.org';
  static const String _commons = 'commons.wikimedia.org';
  static const String _apiPath = '/w/api.php';
  static const Duration _timeout = Duration(seconds: 12);

  /// Video ngắn hơn mức này là trailer / trích đoạn, không phải trọn phim.
  static const int minFilmSeconds = 40 * 60;

  /// Nhãn giấy phép Commons cho phép phát tự do, không cần ghi tên tác giả.
  static const Set<String> _freeLicenses = {'pd', 'cc0'};

  /// Bản chuyển đổi Commons tạo sẵn mà iPhone / Android đều phát được.
  static const String _playableSuffix = '.mpeg4.mov';

  /// Link phát trọn phim trong các file [pages] của Commons; null nếu không có.
  /// Ưu tiên bản dài nhất (bản đầy đủ nhất).
  static Uri? pickFilm(List<Object?> pages) {
    Uri? best;
    var bestSeconds = 0.0;
    for (final page in pages) {
      if (page is! Map) continue;
      final infos = page['videoinfo'];
      if (infos is! List || infos.isEmpty || infos.first is! Map) continue;
      final info = infos.first as Map;
      final seconds = (info['duration'] as num?)?.toDouble() ?? 0;
      final meta = info['extmetadata'];
      final licenseField = meta is Map ? meta['License'] : null;
      final license = licenseField is Map ? licenseField['value'] : null;
      if (seconds < minFilmSeconds ||
          !_freeLicenses.contains('$license'.toLowerCase()) ||
          seconds <= bestSeconds) {
        continue;
      }
      final derivatives = info['derivatives'];
      if (derivatives is! List) continue;
      for (final d in derivatives) {
        if (d is Map && '${d['transcodekey']}'.endsWith(_playableSuffix)) {
          best = Uri.tryParse('${d['src']}');
          bestSeconds = seconds;
          break;
        }
      }
    }
    return best;
  }

  /// Link phát phim có mã TMDB [tmdbId], hoặc null nếu không có / mạng lỗi.
  Future<Uri?> findFilm(int tmdbId) async {
    try {
      final search = await _getJson(_wikidata, {
        'action': 'query',
        'list': 'search',
        'srsearch': 'haswbstatement:P4947=$tmdbId',
        'srlimit': '1',
      });
      final hits = (search['query'] as Map?)?['search'] as List? ?? const [];
      if (hits.isEmpty) return null;
      final item = '${(hits.first as Map)['title']}';

      final entities = await _getJson(_wikidata, {
        'action': 'wbgetentities',
        'ids': item,
        'props': 'claims',
      });
      final claims =
          ((entities['entities'] as Map?)?[item] as Map?)?['claims'] as Map?;
      final files = [
        for (final c in (claims?['P10'] as List? ?? const []))
          '${((c as Map)['mainsnak'] as Map?)?['datavalue']?['value']}',
      ]..sort();
      if (files.isEmpty) return null;

      final commons = await _getJson(_commons, {
        'action': 'query',
        'titles': files.map((f) => 'File:$f').join('|'),
        'prop': 'videoinfo',
        'viprop': 'size|derivatives|extmetadata',
        'viextmetadatafilter': 'License',
        'formatversion': '2',
      });
      return pickFilm(
        (commons['query'] as Map?)?['pages'] as List? ?? const [],
      );
    } catch (_) {
      // Mạng lỗi / bị giới hạn lượt gọi / dữ liệu lạ: coi như không có.
      return null;
    }
  }

  Future<Map<String, Object?>> _getJson(
    String host,
    Map<String, String> params,
  ) async {
    final uri = Uri.https(host, _apiPath, {
      ...params,
      'format': 'json',
      'origin': '*',
    });
    final response = await _client
        .get(uri, headers: const {'User-Agent': AppConfig.httpUserAgent})
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }
    return jsonDecode(response.body) as Map<String, Object?>;
  }
}
