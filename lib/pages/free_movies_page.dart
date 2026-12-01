import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/free_movies/free_movies_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/movie.dart';
import '../widgets/sliver_movie_grid.dart';

/// "Xem tất cả" phim kinh điển xem miễn phí: lưới poster, cuộn gần cuối thì
/// tải thêm trang phim tiếp theo ([FreeMoviesCubit.loadMore]).
class FreeMoviesPage extends StatelessWidget {
  const FreeMoviesPage({super.key});

  /// Mở trang, dùng chung [FreeMoviesCubit] của trang chủ (không tải lại).
  static Future<void> open(BuildContext context) {
    final cubit = context.read<FreeMoviesCubit>();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: cubit, child: const FreeMoviesPage()),
      ),
    );
  }

  /// Còn cách cuối danh sách chừng này (điểm ảnh) thì tải trang tiếp.
  static const double _loadMoreExtent = 800;

  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter < _loadMoreExtent) {
      context.read<FreeMoviesCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          AppStrings.rowFreeClassics,
          style: AppTextStyles.title,
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) => _onScroll(context, n),
        child: BlocBuilder<FreeMoviesCubit, List<Movie>>(
          builder: (context, movies) => CustomScrollView(
            slivers: [
              SliverMovieGrid(movies: movies, heroPrefix: 'free'),
              if (context.read<FreeMoviesCubit>().hasMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.huge),
                    child: Center(
                      child: Text(
                        AppStrings.loadingMore,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
