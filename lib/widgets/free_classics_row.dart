import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/free_movies/free_movies_cubit.dart';
import '../models/movie.dart';
import '../models/movie_category.dart';
import '../pages/free_movies_page.dart';
import '../pages/movie_detail_page.dart';
import 'movie_row.dart';

/// Hàng phim kinh điển xem miễn phí ở trang chủ ([cubit]): phát được nguyên
/// phim ngay trong app. Ẩn khi chưa tải được phim nào.
class FreeClassicsRow extends StatelessWidget {
  const FreeClassicsRow({super.key, required this.title, required this.cubit});

  /// Tiêu đề hàng (cũng là tiêu đề trang "Xem tất cả").
  final String title;

  /// Danh sách phim của hàng (phim kinh điển).
  final FreeMoviesCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FreeMoviesCubit, List<Movie>>(
      bloc: cubit,
      builder: (context, movies) => movies.isEmpty
          ? const SizedBox.shrink()
          : MovieRow(
              category: MovieCategory(
                title: title,
                // Trang chủ chỉ hiện trang đầu; còn lại ở "Xem tất cả".
                movies: movies.take(FreeMoviesCubit.pageSize).toList(),
              ),
              onMovieTap: (movie, tag) =>
                  MovieDetailPage.open(context, movie, tag),
              onSeeAll: () =>
                  FreeMoviesPage.open(context, title: title, cubit: cubit),
            ),
    );
  }
}
