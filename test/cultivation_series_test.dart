import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/blocs/episodes/episode_cubit.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/viet_film.dart';
import 'package:flutter_2026/pages/youtube_film_page.dart';
import 'package:flutter_2026/widgets/viet_films_row.dart';

import 'helpers/test_app.dart';

/// Phim bộ 3 tập (mã giả); ảnh đại diện lấy từ tập 1.
const _series = VietFilm(
  youtubeId: 'aaaaaaaaaa1',
  title: 'Phim Bộ',
  channel: 'Kênh',
  episodes: ['aaaaaaaaaa1', 'aaaaaaaaaa2', 'aaaaaaaaaa3'],
);

/// Phim lẻ (một video).
const _single = VietFilm(
  youtubeId: 'bbbbbbbbbbb',
  title: 'Phim Lẻ',
  channel: 'Kênh',
);

void main() {
  setUp(() {
    // Trình phát giả: bấm vào coi như phát hết tập đang xem.
    YoutubeFilmPage.playerBuilder = (id, onEnded) =>
        TextButton(onPressed: onEnded, child: Text('youtube:$id'));
  });
  tearDown(YoutubeFilmPage.resetPlayer);

  group('Dữ liệu phim tu tiên', () {
    test('Mã YouTube hợp lệ, không trùng; phim bộ lấy ảnh tập 1', () {
      final series = testCatalog.cultivationSeries;
      expect(series, isNotEmpty);
      final all = [for (final s in series) ...s.videoIds];
      expect(all.toSet(), hasLength(all.length));
      expect(all.every((id) => RegExp(r'^[\w-]{11}$').hasMatch(id)), isTrue);
      for (final s in series) {
        if (s.isSeries) {
          expect(s.youtubeId, s.episodes.first, reason: s.title); // ảnh = tập 1
        }
        expect(s.channel, isNotEmpty, reason: s.title);
      }
    });

    test(
      'Đủ 15 bộ, có Kiếm Lai, Sư Huynh A Sư Huynh, Trạch Nhật Phi Thăng',
      () {
        final titles = testCatalog.cultivationSeries.map((s) => s.title);
        expect(titles, hasLength(15));
        expect(
          titles,
          containsAll(<String>[
            'Vạn Cổ Chí Tôn',
            'Sư Huynh Của Tôi Quá Mạnh',
            'Kiếm Lai',
            'Kiếm Lai 2',
            'Sư Huynh A Sư Huynh (Tập 1–90)',
            'Trạch Nhật Phi Thăng',
          ]),
        );
      },
    );

    test('Kiếm Lai (Trần Bình An) đủ 2 mùa trên kênh Tencent Video', () {
      final byTitle = {
        for (final s in testCatalog.cultivationSeries) s.title: s,
      };
      final s1 = byTitle['Kiếm Lai']!;
      expect(s1.episodes, hasLength(26));
      expect(s1.episodes.first, 'lCG3B9M461k'); // EP01
      expect(s1.channel, contains('Tencent'));
      final s2 = byTitle['Kiếm Lai 2']!;
      expect(s2.episodes, hasLength(27));
      expect(s2.episodes.first, 'JNwv6ybjxLA'); // S2 EP01
      expect(s2.episodes.last, 'SiV3JOlCEys'); // S2 EP27 (tập cuối)
      expect(s2.channel, s1.channel);
    });

    test('Trạch Nhật Phi Thăng: tập 1–20 trên kênh iQIYI Animation', () {
      final s = testCatalog.cultivationSeries.firstWhere(
        (s) => s.title == 'Trạch Nhật Phi Thăng',
      );
      expect(s.episodes, hasLength(20));
      expect(s.episodes.first, 'HDAma-gUUQs'); // EP01
      expect(s.episodes.last, 'F99EDhbTy7I'); // EP20
      expect(s.channel, contains('iQIYI'));
    });

    test('Sư Huynh A Sư Huynh: bản gộp chính thức tập 1–90 của YOUKU', () {
      final s = testCatalog.cultivationSeries.firstWhere(
        (s) => s.title.startsWith('Sư Huynh A Sư Huynh'),
      );
      expect(s.isSeries, isFalse);
      expect(s.videoIds, ['-CCwYkvb9xU']);
      expect(s.channel, contains('YOUKU'));
    });

    test('Mục Thần Ký trọn bộ (đủ tập từ tập 1), xếp đầu hàng', () {
      final first = testCatalog.cultivationSeries.first;
      expect(first.title, 'Mục Thần Ký');
      // Tập 1–110 (tập 111 còn chờ công chiếu).
      expect(first.episodes, hasLength(110));
      expect(first.episodes.first, 'MEY1y_VXUBs'); // Tập 1
      expect(first.channel, 'Made By Bilibili Vietnam');
    });
  });

  test('Tên phim bộ kèm số tập; phim lẻ phát đúng một video', () {
    expect(_series.label, 'Phim Bộ · 3 tập');
    expect(_series.videoIds, _series.episodes);
    expect(_single.isSeries, isFalse);
    expect(_single.videoIds, ['bbbbbbbbbbb']);
  });

  test('Chọn tập: bắt đầu tập 1, tập tiếp dừng ở tập cuối', () {
    final cubit = EpisodeCubit(count: 3);
    expect(cubit.state, 0);
    cubit.next();
    expect(cubit.state, 1);
    cubit.select(2);
    expect(cubit.state, 2);
    cubit.next();
    expect(cubit.state, 2);
    cubit.select(5); // không có tập này: giữ nguyên
    expect(cubit.state, 2);
  });

  testWidgets('Phim bộ: phát tập 1, chọn tập khác, hết tập thì sang tập sau', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(testApp(const YoutubeFilmPage(film: _series)));
    await tester.pumpAndSettle();

    expect(find.text('youtube:aaaaaaaaaa1'), findsOneWidget);
    expect(find.text(AppStrings.episodeProgress(1, 3)), findsOneWidget);
    expect(find.text(AppStrings.episodesHeader), findsOneWidget);

    await tester.tap(find.text(AppStrings.episode(3)));
    await tester.pumpAndSettle();
    expect(find.text('youtube:aaaaaaaaaa3'), findsOneWidget);
    expect(find.text(AppStrings.episodeProgress(3, 3)), findsOneWidget);

    // Hết tập cuối: ở lại tập cuối.
    await tester.tap(find.text('youtube:aaaaaaaaaa3'));
    await tester.pumpAndSettle();
    expect(find.text('youtube:aaaaaaaaaa3'), findsOneWidget);

    // Hết tập 1: tự sang tập 2.
    await tester.tap(find.text(AppStrings.episode(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('youtube:aaaaaaaaaa1'));
    await tester.pumpAndSettle();
    expect(find.text('youtube:aaaaaaaaaa2'), findsOneWidget);
    expect(find.text(AppStrings.episodeProgress(2, 3)), findsOneWidget);
  });

  testWidgets('Phim bộ nhiều tập: kéo xuống cuối, tập cuối không bị thanh '
      'điều hướng che và bấm được', (tester) async {
    useIphoneSize(tester);
    // Thanh điều hướng của điện thoại (3 nút Android ≈ 48dp) nằm đè đáy màn
    // hình; app vẽ tràn xuống dưới thanh này.
    const navBar = 48.0;
    tester.view.padding = FakeViewPadding(
      bottom: navBar * tester.view.devicePixelRatio,
    );
    final film = testCatalog.cultivationSeries.first; // Mục Thần Ký
    final count = film.episodes.length;
    await tester.pumpWidget(testApp(YoutubeFilmPage(film: film)));
    await tester.pumpAndSettle();

    // Kéo hết cỡ xuống cuối danh sách tập.
    await tester.drag(find.byType(ListView), const Offset(0, -20000));
    await tester.pumpAndSettle();

    final last = find.text(AppStrings.episode(count));
    final screenBottom =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(
      tester.getRect(last).bottom,
      lessThanOrEqualTo(screenBottom - navBar),
    );

    await tester.tap(last);
    await tester.pumpAndSettle();
    // Trình phát (đứng yên ở trên) chuyển sang tập cuối.
    expect(find.text('youtube:${film.episodes.last}'), findsOneWidget);
  });

  testWidgets('Phim lẻ: không có danh sách tập', (tester) async {
    useIphoneSize(tester);
    await tester.pumpWidget(testApp(const YoutubeFilmPage(film: _single)));
    await tester.pumpAndSettle();

    expect(find.text('youtube:bbbbbbbbbbb'), findsOneWidget);
    expect(find.text(AppStrings.episodesHeader), findsNothing);
    expect(find.text(AppStrings.episode(1)), findsNothing);
  });

  testWidgets('Hàng "Phim tu tiên xem trọn bộ": bấm bộ phim thì phát tập 1', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SingleChildScrollView(
            child: VietFilmsRow(
              title: AppStrings.rowCultivationSeries,
              films: testCatalog.cultivationSeries,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.rowCultivationSeries), findsOneWidget);
    final first = testCatalog.cultivationSeries.first;
    await tester.tap(find.text(first.label));
    await tester.pumpAndSettle();

    expect(find.byType(YoutubeFilmPage), findsOneWidget);
    expect(find.text('youtube:MEY1y_VXUBs'), findsOneWidget);
    expect(find.text(AppStrings.episodeProgress(1, 110)), findsOneWidget);
    expect(find.text(AppStrings.vietFilmSource(first.channel)), findsOneWidget);
  });
}
