import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/common/app_playback.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/free_movie.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/pages/trailer_page.dart';
import 'package:flutter_2026/repositories/movie_source_repository.dart';
import 'package:flutter_2026/pages/video_player_page.dart';
import 'package:flutter_2026/services/internet_archive_api.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes/fake_wikimedia.dart';
import 'helpers/test_app.dart';

Movie _movieReleased(DateTime? date) =>
    Movie(id: 1, title: 'Phim', description: '', rating: 7, releaseDate: date);

/// Phim kinh điển có bản public domain trên Internet Archive (giả).
final _classic = Movie(
  id: 3085,
  title: 'Cô Gái Thứ Sáu',
  originalTitle: 'His Girl Friday',
  description: '',
  rating: 7.6,
  releaseDate: DateTime(1940, 1, 18),
);

/// Internet Archive giả: có His Girl Friday, không có phim nào khác.
InternetArchiveApi _hgfArchive() => InternetArchiveApi(
  client: MockClient((request) async {
    if (request.url.path == '/advancedsearch.php') {
      final hit = request.url.queryParameters['q']!.contains('His Girl Friday');
      return http.Response(
        hit
            ? '{"response":{"docs":[{"identifier":"hgf","title":"His Girl Friday","year":1940}]}}'
            : '{"response":{"docs":[]}}',
        200,
      );
    }
    return http.Response('{"files":[{"name":"hgf.mp4"}]}', 200);
  }),
);

/// Commons giả không có phim; Internet Archive giả có His Girl Friday.
MovieSourceRepository _source() =>
    MovieSourceRepository(commons: offlineCommons(), archive: _hgfArchive());

const _archiveUrl = 'https://archive.org/download/hgf/hgf.mp4';

void main() {
  final today = DateTime.now();
  final upcoming = _movieReleased(today.add(const Duration(days: 30)));
  final released = _movieReleased(today.subtract(const Duration(days: 30)));

  setUp(() {
    // Không phát video thật trong test.
    // Chạm vào trình phát giả = video phát lỗi.
    VideoPlayerPage.playerBuilder = (uri, onFailed) =>
        TextButton(onPressed: onFailed, child: Text('player:$uri'));
  });
  tearDown(VideoPlayerPage.resetPlayer);

  group('Nhãn nút Play', () {
    test('Phim sắp chiếu → Xem trailer', () {
      expect(upcoming.isUpcoming, isTrue);
      expect(
        AppPlayback.labelFor(testCatalog, upcoming),
        AppStrings.watchTrailer,
      );
    });

    test('Phim mới đã ra (còn bản quyền) → Xem trailer', () {
      expect(released.isUpcoming, isFalse);
      expect(
        AppPlayback.labelFor(testCatalog, released),
        AppStrings.watchTrailer,
      );
    });

    test('Phim kinh điển (có thể có bản miễn phí) → Xem phim', () {
      expect(
        AppPlayback.labelFor(testCatalog, _classic),
        AppStrings.watchMovie,
      );
    });

    test('Đã chiếu (kể cả hôm nay) là đã ra; chưa biết ngày coi như đã ra', () {
      expect(_movieReleased(today).isUpcoming, isFalse);
      expect(_movieReleased(null).isUpcoming, isFalse);
    });
  });

  Widget playButton(Movie movie, {MovieSourceRepository? source}) => testApp(
    Builder(
      builder: (context) => TextButton(
        onPressed: () => AppPlayback.play(context, movie),
        child: const Text('play'),
      ),
    ),
    movieSource: source ?? _source(),
  );

  testWidgets('Phim sắp chiếu: mở thẳng trailer, không ghi chú', (
    tester,
  ) async {
    await tester.pumpWidget(playButton(upcoming));
    await tester.tap(find.text('play'));
    await tester.pumpAndSettle();

    expect(find.byType(TrailerPage), findsOneWidget);
    expect(find.text(AppStrings.noFreeVersion), findsNothing);
  });

  testWidgets(
    'Phim kinh điển có bản miễn phí: phát NGUYÊN PHIM ngay trong app',
    (tester) async {
      await tester.pumpWidget(playButton(_classic));
      await tester.tap(find.text('play'));
      await tester.pumpAndSettle();

      expect(find.byType(VideoPlayerPage), findsOneWidget);
      expect(find.text('player:$_archiveUrl'), findsOneWidget);
      // Ghi đúng nguồn phim đang phát.
      expect(
        find.text(
          AppStrings.publicDomainSource(FreeMovieSite.internetArchive.label),
        ),
        findsOneWidget,
      );
      expect(find.byType(TrailerPage), findsNothing);
    },
  );

  testWidgets(
    'Phim có trên Wikimedia Commons: phát bản Commons, ghi đúng nguồn',
    (tester) async {
      const mov = 'https://upload.wikimedia.org/hgf.360p.mpeg4.mov';
      await tester.pumpWidget(
        playButton(
          _classic,
          source: MovieSourceRepository(
            commons: commonsWithFilm(mov),
            archive: InternetArchiveApi(
              client: MockClient((_) async => http.Response('lỗi', 500)),
            ),
          ),
        ),
      );
      await tester.tap(find.text('play'));
      await tester.pumpAndSettle();

      expect(find.text('player:$mov'), findsOneWidget);
      expect(
        find.text(
          AppStrings.publicDomainSource(FreeMovieSite.wikimediaCommons.label),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Nguồn đầu phát lỗi → tự chuyển sang nguồn còn lại; '
      'hết nguồn → báo không phát được', (tester) async {
    const mov = 'https://upload.wikimedia.org/hgf.360p.mpeg4.mov';
    await tester.pumpWidget(
      playButton(
        _classic,
        source: MovieSourceRepository(
          commons: commonsWithFilm(mov),
          archive: _hgfArchive(),
        ),
      ),
    );
    await tester.tap(find.text('play'));
    await tester.pumpAndSettle();
    expect(find.text('player:$_archiveUrl'), findsOneWidget);

    await tester.tap(find.text('player:$_archiveUrl'));
    await tester.pumpAndSettle();
    expect(find.text('player:$_archiveUrl'), findsNothing);
    expect(find.text('player:$mov'), findsOneWidget);
    expect(
      find.text(
        AppStrings.publicDomainSource(FreeMovieSite.wikimediaCommons.label),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('player:$mov'));
    await tester.pumpAndSettle();
    expect(find.textContaining('player:'), findsNothing);
    expect(find.text(AppStrings.playFailed), findsOneWidget);
  });

  testWidgets(
    'Phim mới đã ra: phát trailer trong app, báo chưa có bản miễn phí',
    (tester) async {
      await tester.pumpWidget(playButton(released));
      await tester.tap(find.text('play'));
      await tester.pumpAndSettle();

      expect(find.byType(TrailerPage), findsOneWidget);
      expect(find.text(AppStrings.noFreeVersion), findsOneWidget);
      expect(find.byType(VideoPlayerPage), findsNothing);
    },
  );
}
