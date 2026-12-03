import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/models/media_type.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/repositories/film_catalog.dart';

/// Hai phim Việt (một phim Tết) và hai phim kinh điển, viết như file JSON.
const _vietJson = '''
{
  "channels": {
    "a": {"name": "Kênh A", "note": "ghi chú"},
    "b": {"name": "Kênh B"}
  },
  "films": [
    {"youtubeId": "aaaaaaaaaaa", "title": "Phim A", "channel": "a",
     "year": 2001, "tmdbId": 7}
  ],
  "tet": [
    {"youtubeId": "bbbbbbbbbbb", "title": "Phim Tết B", "channel": "b",
     "year": 2026}
  ]
}
''';
const _classicsJson = '''
{"films": [{"tmdbId": 3085, "title": "His Girl Friday", "year": 1940},
           {"tmdbId": 4808}]}
''';

Movie _movie(int id, {MediaType type = MediaType.movie}) => Movie(
  id: id,
  title: 'x',
  description: '',
  rating: 0,
  releaseDate: null,
  mediaType: type,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Đọc từ JSON', () {
    final catalog = FilmCatalog.fromJson(
      vietFilms: _vietJson,
      freeClassics: _classicsJson,
    );

    test('Tên kênh lấy theo khóa; năm, mã TMDB đọc đúng', () {
      final a = catalog.vietFilms.first;
      expect(a.youtubeId, 'aaaaaaaaaaa');
      expect(a.title, 'Phim A');
      expect(a.channel, 'Kênh A');
      expect(a.year, 2001);
      expect(a.tmdbId, 7);
    });

    test('Phim Tết có danh sách riêng và nằm cuối danh sách phim Việt', () {
      expect(catalog.tetFilms.map((f) => f.youtubeId), ['bbbbbbbbbbb']);
      expect(catalog.vietFilms.map((f) => f.youtubeId), [
        'aaaaaaaaaaa',
        'bbbbbbbbbbb',
      ]);
      expect(catalog.tetFilms.single.channel, 'Kênh B');
      expect(catalog.tetFilms.single.tmdbId, isNull);
    });

    test('Phim kinh điển: lấy mã TMDB theo thứ tự', () {
      expect(catalog.freeClassicIds, [3085, 4808]);
    });

    test('Tìm phim Việt theo mã TMDB, chỉ phim lẻ', () {
      expect(catalog.vietFilmFor(_movie(7))?.youtubeId, 'aaaaaaaaaaa');
      expect(catalog.vietFilmFor(_movie(7, type: MediaType.tv)), isNull);
      expect(catalog.vietFilmFor(_movie(8)), isNull);
    });
  });

  test(
    'Đọc file trong assets: đủ phim Việt, phim Tết, phim kinh điển',
    () async {
      final catalog = await FilmCatalog.load(rootBundle);

      expect(catalog.vietFilms, hasLength(84));
      expect(catalog.tetFilms, hasLength(19));
      expect(catalog.vietFilms.skip(65), catalog.tetFilms);
      expect(catalog.vietFilms.first.title, 'Bố Già (Web Drama)');
      expect(
        catalog.vietFilms.first.channel,
        'TRẤN THÀNH TOWN (kênh của Trấn Thành)',
      );
      expect(catalog.freeClassicIds, hasLength(326));
      expect(catalog.freeClassicIds.first, 3085); // His Girl Friday
      expect(catalog.freeClassicIds.toSet(), hasLength(326)); // không trùng
    },
  );
}
