import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/home/home_cubit.dart';
import '../blocs/home/home_state.dart';
import '../common/app_hero_tags.dart';
import '../common/app_strings.dart';
import '../models/home_filter.dart';
import 'home_rows.dart';
import 'skeletons/home_skeleton.dart';
import 'skeletons/poster_grid_skeleton.dart';
import 'sliver_load_state_view.dart';
import 'sliver_movie_grid.dart';
import 'sliver_my_list_grid.dart';

/// Phần nội dung trang chủ dưới thanh tiêu đề (sliver), theo bộ lọc đang chọn:
/// danh sách của tôi, lưới phim theo thể loại, hoặc các hàng phim.
class HomeContent extends StatelessWidget {
  const HomeContent({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    if (state.filter == HomeFilter.myList) {
      return const SliverMyListGrid(heroPrefix: AppHeroTags.homeMyList);
    }

    final isGenre = state.filter == HomeFilter.genre;
    final data = state.homeData;
    return SliverLoadStateView(
      status: state.status,
      errorMessage: state.errorMessage,
      onRetry: context.read<HomeCubit>().load,
      isEmpty: isGenre
          ? state.genreMovies.isEmpty
          : data == null || (data.featured == null && data.categories.isEmpty),
      emptyIcon: Icons.movie_outlined,
      emptyMessage: AppStrings.noMovies,
      skeleton: isGenre ? const PosterGridSkeleton() : const HomeSkeleton(),
      builder: (context) => isGenre
          ? SliverMovieGrid(
              movies: state.genreMovies,
              heroPrefix: AppHeroTags.genre,
            )
          : HomeRows(data: data!),
    );
  }
}
