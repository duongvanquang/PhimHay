import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/pages/youtube_film_page.dart';
import 'package:flutter_2026/widgets/viet_films_row.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(() {
    // Không chạy trình phát YouTube thật trong test.
    YoutubeFilmPage.playerBuilder = (id, _) => Text('youtube:$id');
  });
  tearDown(YoutubeFilmPage.resetPlayer);

  test('Phim làm bằng AI: mã YouTube hợp lệ, không trùng, có kênh nguồn', () {
    final ids = testCatalog.aiFilms.map((f) => f.youtubeId).toList();
    expect(ids, isNotEmpty);
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids.every((id) => RegExp(r'^[\w-]{11}$').hasMatch(id)), isTrue);
    expect(testCatalog.aiFilms.every((f) => f.channel.isNotEmpty), isTrue);
    expect(testCatalog.aiFilms.every((f) => f.year != null), isTrue);
  });

  test('Phim AI gộp một hàng: phim Việt trước, có phim AI Trung Quốc', () {
    final films = testCatalog.aiFilms;
    final ids = films.map((f) => f.youtubeId).toList();
    expect(ids.first, 'd6-KAHnXCgM'); // Thánh Gióng (Chuyện Xưa TV)
    expect(ids, containsAll(['5VZxtv1d-Ng', '7vJfyDgPc7o'])); // Kuaishou, Kling
    final chinese = films.where(
      (f) => f.channel.contains('Kuaishou') || f.channel.contains('Kling'),
    );
    expect(chinese, hasLength(7));
  });

  test('Thêm phim AI gia đình tiếng Việt của Chuyện Xưa TV, xếp trước', () {
    final ids = testCatalog.aiFilms.map((f) => f.youtubeId).toList();
    expect(ids, contains('soXt2irld4A')); // Mười Bốn Lá Thư Anh Gửi Về
    expect(ids, contains('l7r2cdK-fZU')); // Tấm Cám – Mùa Cúc Họa Mi Năm Ấy
    expect(ids.indexOf('soXt2irld4A'), lessThan(ids.indexOf('5VZxtv1d-Ng')));
    final chuyenXua = testCatalog.aiFilms.where(
      (f) => f.channel == 'Chuyện Xưa TV',
    );
    expect(chuyenXua.length, greaterThanOrEqualTo(10));
  });

  testWidgets('Hàng "Phim làm bằng AI": bấm phim thì phát phim đó', (
    tester,
  ) async {
    useIphoneSize(tester);
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SingleChildScrollView(
            child: VietFilmsRow(
              title: AppStrings.rowAiFilms,
              films: testCatalog.aiFilms,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.rowAiFilms), findsOneWidget);
    final first = testCatalog.aiFilms.first;
    await tester.tap(find.text(first.label));
    await tester.pumpAndSettle();

    expect(find.byType(YoutubeFilmPage), findsOneWidget);
    expect(find.text('youtube:${first.youtubeId}'), findsOneWidget);
    expect(find.text(AppStrings.vietFilmSource(first.channel)), findsOneWidget);
  });
}
