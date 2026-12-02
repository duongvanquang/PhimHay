import 'package:material_ui/material_ui.dart';

import '../blocs/movie_detail/movie_detail_state.dart';
import '../common/app_hero_tags.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import 'skeletons/poster_grid_skeleton.dart';
import 'sliver_movie_grid.dart';

/// Lưới "Phim tương tự" cuối trang chi tiết (sliver): khung chờ khi đang tải,
/// dòng "không có phim" khi rỗng.
class SimilarMoviesGrid extends StatelessWidget {
  const SimilarMoviesGrid({super.key, required this.state});

  final MovieDetailState state;

  @override
  Widget build(BuildContext context) {
    if (state.similarStatus.isLoading) return const PosterGridSkeleton();
    if (state.similar.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.l,
            AppSpacing.none,
            AppSpacing.l,
            AppSpacing.huge,
          ),
          child: Text(AppStrings.noMovies, style: AppTextStyles.secondary),
        ),
      );
    }
    return SliverMovieGrid(
      movies: state.similar,
      heroPrefix: AppHeroTags.similar(state.movie.key),
    );
  }
}
