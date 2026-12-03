import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/movie_detail/movie_detail_state.dart';
import '../common/app_colors.dart';
import '../common/app_playback.dart';
import '../repositories/film_catalog.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import 'app_shimmer.dart';
import 'movie_action_row.dart';
import 'movie_meta_row.dart';
import 'skeletons/text_lines_skeleton.dart';
import 'wide_button.dart';

/// Thông tin phim ở trang chi tiết: tên, năm / thời lượng, nút Phát, mô tả,
/// thể loại, các nút thao tác và tiêu đề "Phim tương tự".
class MovieDetailInfo extends StatelessWidget {
  const MovieDetailInfo({super.key, required this.state});

  final MovieDetailState state;

  @override
  Widget build(BuildContext context) {
    final movie = state.movie;
    final loadingDetails = state.detailsStatus.isLoading;
    final description = movie.description.isNotEmpty
        ? movie.description
        : (loadingDetails ? AppStrings.empty : AppStrings.noDescription);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(movie.title, style: AppTextStyles.headline),
          const SizedBox(height: AppSpacing.sm),
          MovieMetaRow(movie: movie),
          const SizedBox(height: AppSpacing.l),
          WideButton(
            icon: Icons.play_arrow,
            label: AppPlayback.labelFor(context.read<FilmCatalog>(), movie),
            background: AppColors.textPrimary,
            foreground: AppColors.textOnLight,
            onTap: () => AppPlayback.play(context, movie),
          ),
          if (movie.isUpcoming && movie.releaseDate != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.releaseOn(movie.releaseDate!),
              style: AppTextStyles.highlight,
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          if (loadingDetails && description.isEmpty)
            const AppShimmer(child: TextLinesSkeleton())
          else
            Text(description, style: AppTextStyles.body),
          if (movie.genres.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.genreLine(movie.genreText),
              style: AppTextStyles.caption,
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          MovieActionRow(movie: movie),
          const SizedBox(height: AppSpacing.xl),
          const Divider(
            color: AppColors.surface,
            thickness: AppSizes.dividerThick,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(AppStrings.similar, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
