import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/common/app_playback.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/common/app_viet_films.dart';
import 'package:flutter_2026/models/media_type.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/models/viet_film.dart';
import 'package:flutter_2026/pages/trailer_page.dart';
import 'package:flutter_2026/pages/viet_films_page.dart';
import 'package:flutter_2026/pages/youtube_film_page.dart';
import 'package:flutter_2026/widgets/viet_films_row.dart';

import 'helpers/test_app.dart';

/// Phim "Mùa Ổi" trên TMDB (có bản trọn phim trên kênh Viện Phim Việt Nam).
const _muaOi = Movie(
  id: 276689,
  title: 'Mùa Ổi',
  description: '',
  rating: 7,
  releaseDate: null,
);

void main() {
  setUp(() {
    // Không chạy trình phát YouTube thật trong test.
    YoutubeFilmPage.playerBuilder = (id) => Text('youtube:$id');
  });
  tearDown(YoutubeFilmPage.resetPlayer);

  group('Dữ liệu phim Việt', () {
    test('Mã YouTube hợp lệ (11 ký tự), không trùng; mã TMDB không trùng', () {
      final ids = AppVietFilms.films.map((f) => f.youtubeId).toList();
      expect(ids, isNotEmpty);
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids.every((id) => RegExp(r'^[\w-]{11}$').hasMatch(id)), isTrue);
      final tmdb = [for (final f in AppVietFilms.films) ?f.tmdbId];
      expect(tmdb.toSet(), hasLength(tmdb.length));
      // Phim nào cũng ghi kênh nguồn (để hiện đúng nguồn khi phát).
      expect(AppVietFilms.films.every((f) => f.channel.isNotEmpty), isTrue);
    });

    test('Có phim của Trấn Thành (kênh TRẤN THÀNH TOWN), xếp đầu hàng', () {
      final tranThanh = AppVietFilms.films
          .where((f) => f.channel == AppVietFilms.tranThanh)
          .map((f) => f.youtubeId)
          .toList();
      expect(tranThanh, contains('oA-BhGNK7qw')); // Bố Già (web drama)
      expect(tranThanh, hasLength(4));
      expect(AppVietFilms.films.first.channel, AppVietFilms.tranThanh);
    });

    test('Tên hiển thị: có năm thì kèm năm, không rõ năm thì chỉ tên', () {
      const known = VietFilm(
        youtubeId: 'aaaaaaaaaaa',
        title: 'Mùa Ổi',
        year: 2001,
        channel: 'X',
      );
      const unknown = VietFilm(
        youtubeId: 'bbbbbbbbbbb',
        title: 'Kẻ Thế Mạng',
        channel: 'X',
      );
      expect(known.label, 'Mùa Ổi (2001)');
      expect(unknown.label, 'Kẻ Thế Mạng');
    });

    test('Tìm phim Việt theo mã TMDB (chỉ phim lẻ)', () {
      expect(AppVietFilms.forMovie(_muaOi)?.youtubeId, 'EekirrxwHWQ');
      expect(
        AppVietFilms.forMovie(
          const Movie(
            id: 276689,
            title: '',
            description: '',
            rating: 0,
            mediaType: MediaType.tv,
          ),
        ),
        isNull,
      );
    });
  });

  group('Nút Play với phim Việt có bản miễn phí', () {
    test('Hiện "Xem phim" (không phải "Xem trailer")', () {
      expect(AppPlayback.labelFor(_muaOi), AppStrings.watchMovie);
    });

    testWidgets('Phát TRỌN PHIM từ kênh chính thức, ngay trong app', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => AppPlayback.play(context, _muaOi),
              child: const Text('play'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('play'));
      await tester.pumpAndSettle();

      expect(find.byType(YoutubeFilmPage), findsOneWidget);
      expect(find.text('youtube:EekirrxwHWQ'), findsOneWidget);
      expect(
        find.text(AppStrings.vietFilmSource(AppVietFilms.vienPhim)),
        findsOneWidget,
      );
      expect(find.byType(TrailerPage), findsNothing);
    });
  });

  testWidgets('Hàng "Phim Việt Nam xem miễn phí": bấm phim thì phát phim đó', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(
      testApp(
        const Scaffold(body: SingleChildScrollView(child: VietFilmsRow())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.rowVietFilms), findsOneWidget);
    final first = AppVietFilms.films.first;
    await tester.tap(find.text(first.label));
    await tester.pumpAndSettle();

    expect(find.byType(YoutubeFilmPage), findsOneWidget);
    expect(find.text('youtube:${first.youtubeId}'), findsOneWidget);
    // Ghi đúng kênh nguồn của phim đang phát.
    expect(find.text(AppStrings.vietFilmSource(first.channel)), findsOneWidget);
  });

  testWidgets('Xem tất cả phim Việt: lưới đủ phim, cuộn tới phim cuối', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(
      testApp(
        const Scaffold(body: SingleChildScrollView(child: VietFilmsRow())),
      ),
    );
    await tester.pumpAndSettle();
    // Hàng trên trang chủ chỉ hiện phần đầu.
    expect(VietFilmsRow.rowLimit, lessThan(AppVietFilms.films.length));

    await tester.tap(find.text(AppStrings.seeAll));
    await tester.pumpAndSettle();
    expect(find.byType(VietFilmsPage), findsOneWidget);

    final last = AppVietFilms.films.last;
    await tester.scrollUntilVisible(
      find.text(last.label),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(last.label), findsOneWidget);
  });
}
