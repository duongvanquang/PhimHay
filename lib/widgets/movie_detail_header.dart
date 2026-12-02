import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_sizes.dart';
import '../models/movie.dart';
import 'movie_artwork.dart';

/// Ảnh lớn trên cùng trang chi tiết phim (sliver), thu lại thành thanh tiêu đề
/// khi cuộn. [heroTag] trùng tag của poster vừa bấm để ảnh bay sang.
class MovieDetailHeader extends StatelessWidget {
  const MovieDetailHeader({
    super.key,
    required this.movie,
    required this.heroTag,
  });

  final Movie movie;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: AppSizes.detailHeaderHeight,
      pinned: true,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: heroTag,
          child: MovieArtwork(movie: movie, useBackdrop: true),
        ),
      ),
    );
  }
}
