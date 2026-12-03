import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/free_movies/free_movies_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_hero_tags.dart';
import '../common/app_sizes.dart';
import '../models/movie.dart';
import '../widgets/sliver_movie_grid.dart';

/// "Xem tất cả" một hàng phim kinh điển xem miễn phí ([title]): lưới poster, cuộn gần cuối thì
/// tải thêm trang phim tiếp theo ([FreeMoviesCubit.loadMore]).
class FreeMoviesPage extends StatelessWidget {
  const FreeMoviesPage({super.key, required this.title});

  /// Tiêu đề trang (tiêu đề hàng ở trang chủ).
  final String title;

  /// Mở trang, dùng chung [cubit] của hàng ở trang chủ (không tải lại).
  static Future<void> open(
    BuildContext context, {
    required String title,
    required FreeMoviesCubit cubit,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider<FreeMoviesCubit>.value(
        value: cubit,
        child: FreeMoviesPage(title: title),
      ),
    ),
  );

  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter < AppSizes.loadMoreExtent) {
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
        title: Text(title, style: AppTextStyles.title),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) => _onScroll(context, n),
        child: BlocBuilder<FreeMoviesCubit, List<Movie>>(
          builder: (context, movies) => CustomScrollView(
            slivers: [
              SliverMovieGrid(movies: movies, heroPrefix: AppHeroTags.free),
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
