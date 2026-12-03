import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/common/app_playback.dart';
import 'package:flutter_2026/common/app_strings.dart';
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

/// Kênh của Trấn Thành và Viện Phim Việt Nam (tên trong assets/data).
const _tranThanh = 'TRẤN THÀNH TOWN (kênh của Trấn Thành)';
const _vienPhim = 'Viện Phim Việt Nam';

/// Hàng "Phim Việt Nam xem miễn phí" như trên trang chủ.
Widget _vietRow() => SingleChildScrollView(
  child: VietFilmsRow(
    title: AppStrings.rowVietFilms,
    films: testCatalog.vietFilms,
  ),
);

/// Hàng "Phim Tết xem miễn phí" như trên trang chủ.
Widget _tetRow() => SingleChildScrollView(
  child: VietFilmsRow(
    title: AppStrings.rowTetFilms,
    films: testCatalog.tetFilms,
  ),
);

void main() {
  setUp(() {
    // Không chạy trình phát YouTube thật trong test.
    YoutubeFilmPage.playerBuilder = (id, _) => Text('youtube:$id');
  });
  tearDown(YoutubeFilmPage.resetPlayer);

  group('Dữ liệu phim Việt', () {
    test('Mã YouTube hợp lệ (11 ký tự), không trùng; mã TMDB không trùng', () {
      final ids = testCatalog.vietFilms.map((f) => f.youtubeId).toList();
      expect(ids, isNotEmpty);
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids.every((id) => RegExp(r'^[\w-]{11}$').hasMatch(id)), isTrue);
      final tmdb = [for (final f in testCatalog.vietFilms) ?f.tmdbId];
      expect(tmdb.toSet(), hasLength(tmdb.length));
      // Phim nào cũng ghi kênh nguồn (để hiện đúng nguồn khi phát).
      expect(testCatalog.vietFilms.every((f) => f.channel.isNotEmpty), isTrue);
    });

    test('Có phim của Trấn Thành (kênh TRẤN THÀNH TOWN), xếp đầu hàng', () {
      final tranThanh = testCatalog.vietFilms
          .where((f) => f.channel == _tranThanh)
          .map((f) => f.youtubeId)
          .toList();
      expect(tranThanh, contains('oA-BhGNK7qw')); // Bố Già (web drama)
      expect(tranThanh, hasLength(4));
      expect(testCatalog.vietFilms.first.channel, _tranThanh);
    });

    test('Phim Tết: mới nhất trước, không lặp ở hàng phim Việt', () {
      final tet = testCatalog.tetFilms.map((f) => f.youtubeId).toList();
      // Mới nhất đứng đầu: Cậu Út Cậu Con Cúc phần 5 (Tết 2026, Huỳnh Lập).
      expect(tet.first, 'aw6rLeAo4gk');
      // Vẫn có trong danh sách phim Việt đầy đủ (Xem tất cả, báo phim mới)...
      final all = testCatalog.vietFilms.map((f) => f.youtubeId).toList();
      expect(all, containsAll(tet));
      // ...nhưng không lặp lại trên hàng phim Việt ở trang chủ.
      expect(all.take(VietFilmsRow.rowLimit).where(tet.contains), isEmpty);
      expect(
        tet,
        containsAll(<String>[
          'orvlp8ikMsA', // Cậu Út Cậu Con Cúc phần 1 (Huỳnh Lập)
          'A-Zbzn5X6uc', // Mắc Gì Tết (Ngọc Thanh Tâm)
          '_IHdLC5OkoA', // Chuyện Tết (Thu Trang)
          'M73zNzBazdk', // Tết Miền Quê (Quách Ngọc Tuyên)
          'AkcXqPGs50E', // Về Nhà Ăn Tết (Hồ Bích Trâm)
          'j0PRorno7Ag', // Về Quê Có Gì Vui 2 (Duy Khánh)
        ]),
      );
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
      expect(testCatalog.vietFilmFor(_muaOi)?.youtubeId, 'EekirrxwHWQ');
      expect(
        testCatalog.vietFilmFor(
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
      expect(AppPlayback.labelFor(testCatalog, _muaOi), AppStrings.watchMovie);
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
      expect(find.text(AppStrings.vietFilmSource(_vienPhim)), findsOneWidget);
      expect(find.byType(TrailerPage), findsNothing);
    });
  });

  testWidgets('Hàng "Phim Việt Nam xem miễn phí": bấm phim thì phát phim đó', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(testApp(Scaffold(body: _vietRow())));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.rowVietFilms), findsOneWidget);
    final first = testCatalog.vietFilms.first;
    await tester.tap(find.text(first.label));
    await tester.pumpAndSettle();

    expect(find.byType(YoutubeFilmPage), findsOneWidget);
    expect(find.text('youtube:${first.youtubeId}'), findsOneWidget);
    // Ghi đúng kênh nguồn của phim đang phát.
    expect(find.text(AppStrings.vietFilmSource(first.channel)), findsOneWidget);
  });

  testWidgets('Hàng "Phim Tết xem miễn phí": bấm phim thì phát phim đó', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(testApp(Scaffold(body: _tetRow())));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.rowTetFilms), findsOneWidget);
    final first = testCatalog.tetFilms.first;
    await tester.tap(find.text(first.label));
    await tester.pumpAndSettle();

    expect(find.byType(YoutubeFilmPage), findsOneWidget);
    expect(find.text('youtube:${first.youtubeId}'), findsOneWidget);
    expect(find.text(AppStrings.vietFilmSource(first.channel)), findsOneWidget);
  });

  testWidgets('Xem tất cả phim Tết: chỉ phim Tết, cuộn tới phim cuối', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(testApp(Scaffold(body: _tetRow())));
    await tester.pumpAndSettle();
    expect(VietFilmsRow.rowLimit, lessThan(testCatalog.tetFilms.length));

    await tester.tap(find.text(AppStrings.seeAll));
    await tester.pumpAndSettle();
    expect(find.byType(VietFilmsPage), findsOneWidget);
    expect(find.text(AppStrings.rowTetFilms), findsOneWidget); // tiêu đề trang
    // Không lẫn phim không phải phim Tết (Bố Già của Trấn Thành).
    expect(find.text(testCatalog.vietFilms.first.label), findsNothing);

    final last = testCatalog.tetFilms.last;
    await tester.scrollUntilVisible(
      find.text(last.label),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(last.label), findsOneWidget);
  });

  testWidgets('Xem tất cả phim Việt: lưới đủ phim, cuộn tới phim cuối', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(testApp(Scaffold(body: _vietRow())));
    await tester.pumpAndSettle();
    // Hàng trên trang chủ chỉ hiện phần đầu.
    expect(VietFilmsRow.rowLimit, lessThan(testCatalog.vietFilms.length));

    await tester.tap(find.text(AppStrings.seeAll));
    await tester.pumpAndSettle();
    expect(find.byType(VietFilmsPage), findsOneWidget);

    final last = testCatalog.vietFilms.last;
    await tester.scrollUntilVisible(
      find.text(last.label),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(last.label), findsOneWidget);
  });
}
