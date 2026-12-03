import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/blocs/free_movies/free_movies_cubit.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/pages/free_movies_page.dart';
import 'package:flutter_2026/widgets/movie_poster.dart';

import 'helpers/test_app.dart';

void main() {
  final ids = [for (var i = 0; i < 45; i++) 100 + i];

  testWidgets('Trang Xem tất cả: lưới phim miễn phí, cuộn xuống thì tải thêm', (
    tester,
  ) async {
    useIphoneSize(tester);
    final cubit = FreeMoviesCubit(fakeRepository(), ids: ids);
    await cubit.load();
    await tester.pumpWidget(
      testApp(
        BlocProvider.value(
          value: cubit,
          child: const FreeMoviesPage(title: AppStrings.rowFreeClassics),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.rowFreeClassics), findsOneWidget);
    expect(find.byType(MoviePoster), findsWidgets);
    expect(cubit.state, hasLength(FreeMoviesCubit.pageSize));

    for (var i = 0; i < 6 && cubit.hasMore; i++) {
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -3000),
        3000,
      );
      await tester.pumpAndSettle();
    }
    expect(cubit.state, hasLength(ids.length));
    expect(cubit.hasMore, isFalse);
    await cubit.close();
  });
}
