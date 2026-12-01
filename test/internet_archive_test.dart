import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_2026/models/free_movie.dart';
import 'package:flutter_2026/models/media_type.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/repositories/movie_source_repository.dart';
import 'package:flutter_2026/services/internet_archive_api.dart';

import 'fakes/fake_wikimedia.dart';
import 'helpers/test_app.dart';

Map<String, Object?> _doc(String id, String title, Object? year) => {
  'identifier': id,
  'title': title,
  'year': ?year,
};

/// Internet Archive giả: trả kết quả tìm và danh sách file do test chọn.
MockClient _archive({
  List<Map<String, Object?>> docs = const [],
  Map<String, List<String>> files = const {},
  List<Uri>? requests,
}) => MockClient((request) async {
  requests?.add(request.url);
  if (request.url.path == '/advancedsearch.php') {
    return http.Response(
      jsonEncode({
        'response': {'numFound': docs.length, 'docs': docs},
      }),
      200,
    );
  }
  final id = request.url.pathSegments.last;
  return http.Response(
    jsonEncode({
      'files': [
        for (final name in files[id] ?? const <String>[]) {'name': name},
      ],
    }),
    200,
  );
});

void main() {
  group('Chọn đúng phim', () {
    test('Khớp tên (bỏ dấu câu, hoa thường) và năm lệch tối đa 1', () {
      final picked = InternetArchiveApi.candidates(
        [
          _doc('a', 'His Girl Friday (Colorized)', 1993),
          _doc('b', 'his girl friday', 1940),
          _doc('c', 'His Girl Friday', 1941),
          _doc('d', 'Friday the 13th', 1940),
          _doc('e', 'His Girl Friday', null),
        ],
        'His Girl Friday',
        1940,
      );
      expect(picked.map((d) => d['identifier']), ['b', 'c', 'e']);
    });

    test('Năm ghi dạng "1940-01-18" vẫn đọc được', () {
      expect(
        InternetArchiveApi.candidates(
          [_doc('x', 'Detour', '1945-11-30')],
          'Detour',
          1945,
        ),
        hasLength(1),
      );
    });

    test('Chọn file MP4 nguyên phim, bỏ bản bị chia nhiều phần', () {
      expect(
        InternetArchiveApi.videoFile(['a.ogv', 'a.mp4', 'a.mkv']),
        'a.mp4',
      );
      expect(
        InternetArchiveApi.videoFile([
          'nosferatu-1of5_512kb.mp4',
          'nosferatu-2of5_512kb.mp4',
        ]),
        isNull,
      );
      expect(
        InternetArchiveApi.videoFile(['Film Part 1.mp4', 'Film Part 2.mp4']),
        isNull,
      );
      expect(InternetArchiveApi.videoFile(['a.mpeg', 'a.ogv']), isNull);
    });
  });

  group('Tìm trên Internet Archive', () {
    test('Chỉ tìm phim public domain có bản MP4, trả link phát', () async {
      final requests = <Uri>[];
      final api = InternetArchiveApi(
        client: _archive(
          docs: [_doc('his_girl_friday', 'His Girl Friday', 1940)],
          files: {
            'his_girl_friday': ['his girl friday.mp4'],
          },
          requests: requests,
        ),
      );
      final uri = await api.findPublicDomainMovie('His Girl Friday', 1940);

      expect(
        uri.toString(),
        'https://archive.org/download/his_girl_friday/his%20girl%20friday.mp4',
      );
      final q = requests.first.queryParameters['q']!;
      expect(q, contains('licenseurl:*publicdomain*'));
      expect(q, contains('collection:feature_films'));
      expect(q, contains('title:("His Girl Friday")'));
    });

    test('Bản đầu chỉ có file chia phần → thử bản tiếp theo', () async {
      final api = InternetArchiveApi(
        client: _archive(
          docs: [
            _doc('parts', 'Nosferatu', 1922),
            _doc('whole', 'Nosferatu', 1922),
          ],
          files: {
            'parts': ['n-1of5.mp4', 'n-2of5.mp4'],
            'whole': ['nosferatu.mp4'],
          },
        ),
      );
      expect(
        (await api.findPublicDomainMovie('Nosferatu', 1922))?.pathSegments.last,
        'nosferatu.mp4',
      );
    });

    test(
      'Không có kết quả hoặc mạng lỗi → null (không làm hỏng nút Play)',
      () async {
        expect(
          await InternetArchiveApi(client: _archive())
              .findPublicDomainMovie('Avengers: Doomsday', 2026),
          isNull,
        );
        final broken = InternetArchiveApi(
          client: MockClient((_) async => http.Response('lỗi', 500)),
        );
        expect(await broken.findPublicDomainMovie('Detour', 1945), isNull);
      },
    );
  });

  group('Nguồn phim cho nút Play', () {
    Movie movie({
      int year = 1940,
      MediaType type = MediaType.movie,
      String original = 'His Girl Friday',
    }) => Movie(
      id: 3085,
      title: 'Cô Gái Thứ Sáu',
      originalTitle: original,
      description: '',
      rating: 7.6,
      mediaType: type,
      releaseDate: DateTime(year, 1, 18),
    );

    test('Phim cũ (≤ 1977) → tìm theo TÊN GỐC + năm', () async {
      final requests = <Uri>[];
      final source = MovieSourceRepository(
        commons: offlineCommons(),
        archive: InternetArchiveApi(
          client: _archive(
            docs: [_doc('his_girl_friday', 'His Girl Friday', 1940)],
            files: {
              'his_girl_friday': ['his_girl_friday.mp4'],
            },
            requests: requests,
          ),
        ),
      );
      expect(await source.findFullMovies(movie()), [
        FreeMovie(
          uri: Uri.parse(
            'https://archive.org/download/his_girl_friday/his_girl_friday.mp4',
          ),
          site: FreeMovieSite.internetArchive,
        ),
      ]);
      expect(
        requests.first.queryParameters['q'],
        contains('"His Girl Friday"'),
      );
    });

    test(
      'Phim mới (> 1977) hoặc phim bộ → không tìm, không có bản miễn phí',
      () async {
        final requests = <Uri>[];
        final source = MovieSourceRepository(
          commons: offlineCommons(),
          archive: InternetArchiveApi(client: _archive(requests: requests)),
        );
        expect(await source.findFullMovies(movie(year: 2026)), isEmpty);
        expect(await source.findFullMovies(movie(type: MediaType.tv)), isEmpty);
        expect(requests, isEmpty);
      },
    );

    test(
      'Hỏi lại cùng phim → dùng kết quả đã nhớ, không gọi mạng lần hai',
      () async {
        final requests = <Uri>[];
        final source = MovieSourceRepository(
          commons: offlineCommons(),
          archive: InternetArchiveApi(
            client: _archive(
              docs: [_doc('his_girl_friday', 'His Girl Friday', 1940)],
              files: {
                'his_girl_friday': ['his_girl_friday.mp4'],
              },
              requests: requests,
            ),
          ),
        );
        await source.findFullMovies(movie());
        final calls = requests.length;
        await source.findFullMovies(movie());
        expect(requests.length, calls);
      },
    );

    test('Archive không có → dùng Commons (tìm đúng mã TMDB)', () async {
      final commonsCalls = <Uri>[];
      final source = MovieSourceRepository(
        commons: commonsWithFilm(
          'https://upload.wikimedia.org/f.mov',
          requests: commonsCalls,
        ),
        archive: InternetArchiveApi(client: _archive()),
      );
      expect(await source.findFullMovies(movie()), [
        FreeMovie(
          uri: Uri.parse('https://upload.wikimedia.org/f.mov'),
          site: FreeMovieSite.wikimediaCommons,
        ),
      ]);
      expect(
        commonsCalls.first.queryParameters['srsearch'],
        'haswbstatement:P4947=3085',
      );
    });

    test('Cả hai có → Archive trước (H.264, máy nào cũng phát được), '
        'Commons để dự phòng khi Archive phát lỗi', () async {
      final source = MovieSourceRepository(
        commons: commonsWithFilm('https://upload.wikimedia.org/f.mov'),
        archive: InternetArchiveApi(
          client: _archive(
            docs: [_doc('his_girl_friday', 'His Girl Friday', 1940)],
            files: {
              'his_girl_friday': ['his_girl_friday.mp4'],
            },
          ),
        ),
      );
      expect((await source.findFullMovies(movie())).map((m) => m.site), [
        FreeMovieSite.internetArchive,
        FreeMovieSite.wikimediaCommons,
      ]);
    });

    test('Nút Play hiện "Xem phim" chỉ khi phim có thể có bản miễn phí', () {
      expect(MovieSourceRepository.mayHaveFreeVersion(movie()), isTrue);
      expect(
        MovieSourceRepository.mayHaveFreeVersion(movie(year: 2026)),
        isFalse,
      );
      expect(
        MovieSourceRepository.mayHaveFreeVersion(movie(type: MediaType.tv)),
        isFalse,
      );
    });
  });
}
