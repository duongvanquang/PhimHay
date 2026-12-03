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
           {"tmdbId": 4808}],
 "robot": [{"tmdbId": 45607, "title": "The Phantom Creeps", "year": 1939},
           {"tmdbId": 4808}]}
''';

/// Phim làm bằng AI: cùng dạng file phim Việt (kênh + danh sách phim).
const _aiJson = '''
{
  "channels": {"c": {"name": "Kênh C", "note": "ghi chú"}},
  "films": [
    {"youtubeId": "ccccccccccc", "title": "Phim AI C", "channel": "c",
     "year": 2025}
  ]
}
''';

/// Phim bộ: không có "youtubeId", ảnh lấy từ tập 1.
const _seriesJson = '''
{
  "channels": {"d": {"name": "Kênh D"}},
  "films": [
    {"title": "Phim Bộ D", "channel": "d",
     "episodes": ["ddddddddd01", "ddddddddd02"]}
  ]
}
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
      aiFilms: _aiJson,
      cultivationSeries: _seriesJson,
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

    test('Phim kinh điển: lấy mã TMDB theo thứ tự; bỏ qua danh sách khác', () {
      // Hàng phim robot đã bỏ: danh sách "robot" cũ (nếu còn) không được đọc.
      expect(catalog.freeClassicIds, [3085, 4808]);
    });

    test('Phim làm bằng AI: đọc kênh, năm; không lẫn vào phim Việt', () {
      final c = catalog.aiFilms.single;
      expect(c.youtubeId, 'ccccccccccc');
      expect(c.title, 'Phim AI C');
      expect(c.channel, 'Kênh C');
      expect(c.year, 2025);
      expect(
        catalog.vietFilms.map((f) => f.youtubeId),
        isNot(contains(c.youtubeId)),
      );
    });

    test('Phim bộ: đọc danh sách tập theo thứ tự, ảnh lấy từ tập 1', () {
      expect(catalog.aiFilms.map((f) => f.youtubeId), ['ccccccccccc']);
      final d = catalog.cultivationSeries.single;
      expect(d.title, 'Phim Bộ D');
      expect(d.channel, 'Kênh D');
      expect(d.episodes, ['ddddddddd01', 'ddddddddd02']);
      expect(d.youtubeId, 'ddddddddd01');
      expect(d.isSeries, isTrue);
      // Phim lẻ không có danh sách tập.
      expect(catalog.vietFilms.first.episodes, isEmpty);
      expect(catalog.vietFilms.first.isSeries, isFalse);
    });

    test('Tìm phim Việt theo mã TMDB, chỉ phim lẻ', () {
      expect(catalog.vietFilmFor(_movie(7))?.youtubeId, 'aaaaaaaaaaa');
      expect(catalog.vietFilmFor(_movie(7, type: MediaType.tv)), isNull);
      expect(catalog.vietFilmFor(_movie(8)), isNull);
    });
  });

  test(
    'Đọc file trong assets: đủ phim Việt, Tết, kinh điển, AI, tu tiên',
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
      // 326 phim kinh điển (hàng phim robot đã bỏ).
      expect(catalog.freeClassicIds, hasLength(326));
      expect(catalog.freeClassicIds.first, 3085); // His Girl Friday
      expect(catalog.freeClassicIds.toSet(), hasLength(326)); // không trùng
      expect(catalog.freeClassicIds, isNot(contains(45607))); // phim robot cũ
      // Phim làm bằng AI gộp một hàng: phim Việt trước, rồi phim Trung Quốc.
      expect(catalog.aiFilms.length, greaterThan(15));
      expect(catalog.aiFilms.first.youtubeId, 'd6-KAHnXCgM'); // Thánh Gióng
      // Phim tu tiên trọn bộ: Mục Thần Ký đầu tiên.
      expect(catalog.cultivationSeries, hasLength(15));
      expect(catalog.cultivationSeries.first.title, 'Mục Thần Ký');
    },
  );
}
