import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_2026/common/app_config.dart';
import 'package:flutter_2026/services/wikimedia_commons_api.dart';

const _filmMov =
    'https://upload.wikimedia.org/wikipedia/commons/transcoded/a/ab/Film.webm/Film.webm.360p.mpeg4.mov';
const _trailerMov =
    'https://upload.wikimedia.org/wikipedia/commons/transcoded/c/cd/Trailer.webm/Trailer.webm.360p.mpeg4.mov';

/// Một file video trên Commons (dạng formatversion=2).
Map<String, Object?> _page(
  String title, {
  required double seconds,
  String license = 'pd',
  String? mov,
}) => {
  'title': title,
  'videoinfo': [
    {
      'duration': seconds,
      'extmetadata': {
        'License': {'value': license},
      },
      'derivatives': [
        {
          'src': 'https://upload.wikimedia.org/x.240p.vp9.webm',
          'transcodekey': '240p.vp9.webm',
        },
        if (mov != null) {'src': mov, 'transcodekey': '360p.mpeg4.mov'},
      ],
    },
  ],
};

/// Wikidata + Commons giả. [item] null = không có phim nào mang mã TMDB đó.
MockClient _wiki({
  String? item = 'Q1066714',
  List<String> files = const ['Film.webm', 'Trailer.webm'],
  List<Map<String, Object?>>? pages,
  List<http.Request>? requests,
}) => MockClient((request) async {
  requests?.add(request);
  final q = request.url.queryParameters;
  final Object body;
  if (request.url.host == 'www.wikidata.org' && q['list'] == 'search') {
    body = {
      'query': {
        'search': [
          if (item != null) {'title': item},
        ],
      },
    };
  } else if (request.url.host == 'www.wikidata.org') {
    body = {
      'entities': {
        item: {
          'claims': {
            'P10': [
              for (final f in files)
                {
                  'mainsnak': {
                    'datavalue': {'value': f},
                  },
                },
            ],
          },
        },
      },
    };
  } else {
    body = {
      'query': {
        'pages':
            pages ??
            [
              _page('File:Trailer.webm', seconds: 109, mov: _trailerMov),
              _page('File:Film.webm', seconds: 5752, mov: _filmMov),
            ],
      },
    };
  }
  return http.Response(jsonEncode(body), 200);
});

void main() {
  group('Chọn file phim trên Commons', () {
    test('Chọn bản TRỌN PHIM (≥ 40 phút), bỏ trailer, lấy bản .mov iPhone '
        'phát được', () {
      expect(
        WikimediaCommonsApi.pickFilm([
          _page('File:Trailer.webm', seconds: 109, mov: _trailerMov),
          _page('File:Film.webm', seconds: 5752, mov: _filmMov),
        ]).toString(),
        _filmMov,
      );
    });

    test('Chỉ có trailer / trích đoạn → null (không phát nhầm trailer)', () {
      expect(
        WikimediaCommonsApi.pickFilm([
          _page('File:Trailer.webm', seconds: 109, mov: _trailerMov),
        ]),
        isNull,
      );
    });

    test('Chỉ nhận phim public domain (không cần ghi tên tác giả)', () {
      expect(
        WikimediaCommonsApi.pickFilm([
          _page(
            'File:Film.webm',
            seconds: 5752,
            license: 'cc-by-sa-4.0',
            mov: _filmMov,
          ),
        ]),
        isNull,
      );
      expect(
        WikimediaCommonsApi.pickFilm([
          _page('File:Film.webm', seconds: 5752, license: 'cc0', mov: _filmMov),
        ]),
        isNotNull,
      );
    });

    test('Không có bản .mov (chỉ có webm iPhone không phát được) → null', () {
      expect(
        WikimediaCommonsApi.pickFilm([_page('File:Film.webm', seconds: 5752)]),
        isNull,
      );
    });

    test('Dữ liệu thiếu / lạ → null, không lỗi', () {
      expect(
        WikimediaCommonsApi.pickFilm([
          {'title': 'File:Missing.webm', 'missing': true},
          {'title': 'File:Odd.webm', 'videoinfo': 'odd'},
        ]),
        isNull,
      );
    });
  });

  group('Tìm phim theo mã TMDB', () {
    test('Tìm qua Wikidata (mã TMDB) rồi lấy file trên Commons', () async {
      final requests = <http.Request>[];
      final api = WikimediaCommonsApi(client: _wiki(requests: requests));

      expect((await api.findFilm(3085)).toString(), _filmMov);

      expect(
        requests[0].url.queryParameters['srsearch'],
        'haswbstatement:P4947=3085',
      );
      expect(requests[1].url.queryParameters['ids'], 'Q1066714');
      expect(
        requests[2].url.queryParameters['titles'],
        'File:Film.webm|File:Trailer.webm',
      );
      // Wikimedia yêu cầu app tự giới thiệu qua User-Agent.
      for (final r in requests) {
        expect(r.headers['User-Agent'], AppConfig.httpUserAgent);
      }
    });

    test('Wikidata không có phim → null, không gọi thêm', () async {
      final requests = <http.Request>[];
      final api = WikimediaCommonsApi(
        client: _wiki(item: null, requests: requests),
      );
      expect(await api.findFilm(1), isNull);
      expect(requests, hasLength(1));
    });

    test('Phim không có file video → null, không gọi Commons', () async {
      final requests = <http.Request>[];
      final api = WikimediaCommonsApi(
        client: _wiki(files: const [], requests: requests),
      );
      expect(await api.findFilm(3085), isNull);
      expect(requests, hasLength(2));
    });

    test('Bị giới hạn lượt gọi (429) hoặc mạng lỗi → null', () async {
      final limited = WikimediaCommonsApi(
        client: MockClient((_) async => http.Response('too many', 429)),
      );
      expect(await limited.findFilm(3085), isNull);
      final broken = WikimediaCommonsApi(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      expect(await broken.findFilm(3085), isNull);
    });
  });
}
