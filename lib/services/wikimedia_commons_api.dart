import 'dart:convert';

import 'package:http/http.dart' as http;

import '../common/app_config.dart';
import '../common/app_strings.dart';
import '../common/app_wikimedia.dart';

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

  /// Link phát trọn phim trong các file [pages] của Commons; null nếu không có.
  /// Ưu tiên bản dài nhất (bản đầy đủ nhất).
  static Uri? pickFilm(List<Object?> pages) {
    Uri? best;
    var bestSeconds = AppWikimedia.noDuration;
    for (final page in pages) {
      if (page is! Map) continue;
      final infos = page[AppWikimedia.keyVideoInfo];
      if (infos is! List || infos.isEmpty || infos.first is! Map) continue;
      final info = infos.first as Map;
      final seconds =
          (info[AppWikimedia.keyDuration] as num?)?.toDouble() ??
          AppWikimedia.noDuration;
      final meta = info[AppWikimedia.keyExtMetadata];
      final licenseField = meta is Map ? meta[AppWikimedia.keyLicense] : null;
      final license = licenseField is Map
          ? licenseField[AppWikimedia.keyValue]
          : null;
      if (seconds < AppWikimedia.minFilmSeconds ||
          !AppWikimedia.freeLicenses.contains(
            license.toString().toLowerCase(),
          ) ||
          seconds <= bestSeconds) {
        continue;
      }
      final derivatives = info[AppWikimedia.keyDerivatives];
      if (derivatives is! List) continue;
      for (final d in derivatives) {
        if (d is Map &&
            d[AppWikimedia.keyTranscodeKey].toString().endsWith(
              AppWikimedia.playableSuffix,
            )) {
          best = Uri.tryParse(d[AppWikimedia.keySrc].toString());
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
      final search = await _getJson(AppWikimedia.wikidataHost, {
        AppWikimedia.paramAction: AppWikimedia.actionQuery,
        AppWikimedia.paramList: AppWikimedia.listSearch,
        AppWikimedia.paramSearch: AppWikimedia.tmdbStatement(tmdbId),
        AppWikimedia.paramSearchLimit: AppWikimedia.searchLimitOne,
      });
      final hits =
          (search[AppWikimedia.keyQuery] as Map?)?[AppWikimedia.keySearch]
              as List? ??
          const [];
      if (hits.isEmpty) return null;
      final item = (hits.first as Map)[AppWikimedia.keyTitle].toString();

      final entities = await _getJson(AppWikimedia.wikidataHost, {
        AppWikimedia.paramAction: AppWikimedia.actionGetEntities,
        AppWikimedia.paramIds: item,
        AppWikimedia.paramProps: AppWikimedia.propClaims,
      });
      final claims =
          ((entities[AppWikimedia.keyEntities] as Map?)?[item]
                  as Map?)?[AppWikimedia.keyClaims]
              as Map?;
      final files = [
        for (final c
            in (claims?[AppWikimedia.videoProperty] as List? ?? const []))
          (((c as Map)[AppWikimedia.keyMainSnak]
                  as Map?)?[AppWikimedia.keyDataValue]?[AppWikimedia.keyValue])
              .toString(),
      ]..sort();
      if (files.isEmpty) return null;

      final commons = await _getJson(AppWikimedia.commonsHost, {
        AppWikimedia.paramAction: AppWikimedia.actionQuery,
        AppWikimedia.paramTitles: files
            .map(AppWikimedia.fileTitle)
            .join(AppWikimedia.titleSeparator),
        AppWikimedia.paramProp: AppWikimedia.propVideoInfo,
        AppWikimedia.paramVideoInfoProps: AppWikimedia.videoInfoProps,
        AppWikimedia.paramMetadataFilter: AppWikimedia.metadataFilterLicense,
        AppWikimedia.paramFormatVersion: AppWikimedia.formatVersion2,
      });
      return pickFilm(
        (commons[AppWikimedia.keyQuery] as Map?)?[AppWikimedia.keyPages]
                as List? ??
            const [],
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
    final uri = Uri.https(host, AppWikimedia.apiPath, {
      ...params,
      AppWikimedia.paramFormat: AppWikimedia.formatJson,
      AppWikimedia.paramOrigin: AppWikimedia.originAny,
    });
    final response = await _client
        .get(
          uri,
          headers: const {
            AppWikimedia.headerUserAgent: AppConfig.httpUserAgent,
          },
        )
        .timeout(AppWikimedia.timeout);
    if (response.statusCode != AppWikimedia.httpOk) {
      throw http.ClientException(
        AppStrings.httpError(response.statusCode),
        uri,
      );
    }
    return jsonDecode(response.body) as Map<String, Object?>;
  }
}
