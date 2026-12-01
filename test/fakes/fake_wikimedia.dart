import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_2026/services/wikimedia_commons_api.dart';

/// Wikidata + Commons giả: mọi mã TMDB đều khớp phim "Q1" có 1 file trọn phim
/// public domain (92 phút), bản .mov phát được ở [mov].
WikimediaCommonsApi commonsWithFilm(String mov, {List<Uri>? requests}) =>
    WikimediaCommonsApi(
      client: MockClient((request) async {
        requests?.add(request.url);
        final q = request.url.queryParameters;
        final Object body;
        if (q['list'] == 'search') {
          body = {
            'query': {
              'search': [
                {'title': 'Q1'},
              ],
            },
          };
        } else if (q['action'] == 'wbgetentities') {
          body = {
            'entities': {
              'Q1': {
                'claims': {
                  'P10': [
                    {
                      'mainsnak': {
                        'datavalue': {'value': 'Film.webm'},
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
              'pages': [
                {
                  'title': 'File:Film.webm',
                  'videoinfo': [
                    {
                      'duration': 5520,
                      'extmetadata': {
                        'License': {'value': 'pd'},
                      },
                      'derivatives': [
                        {'src': mov, 'transcodekey': '360p.mpeg4.mov'},
                      ],
                    },
                  ],
                },
              ],
            },
          };
        }
        return http.Response(jsonEncode(body), 200);
      }),
    );
