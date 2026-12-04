import 'package:material_ui/material_ui.dart';

import '../common/app_limits.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/viet_film.dart';
import 'episode_grid.dart';

/// Thông tin dưới trình phát: tên phim, kênh nguồn; phim bộ thêm tập đang xem
/// ([episodeIndex]) và danh sách tập để chọn ([onEpisodeSelected]).
class YoutubeFilmDetails extends StatelessWidget {
  const YoutubeFilmDetails({
    super.key,
    required this.film,
    required this.episodeIndex,
    required this.onEpisodeSelected,
  });

  final VietFilm film;
  final int episodeIndex;
  final ValueChanged<int> onEpisodeSelected;

  @override
  Widget build(BuildContext context) {
    final count = film.videoIds.length;
    return ListView(
      // Chừa chỗ cho thanh điều hướng của máy (3 nút / thanh vuốt) ở đáy màn
      // hình: kéo hết cỡ thì tập cuối nằm trên thanh đó, bấm được.
      padding:
          const EdgeInsets.all(AppSpacing.screen) +
          EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        Text(film.label, style: AppTextStyles.title),
        if (film.isSeries) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.episodeProgress(
              episodeIndex + AppLimits.firstEpisodeNumber,
              count,
            ),
            style: AppTextStyles.body,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppStrings.vietFilmSource(film.channel),
          style: AppTextStyles.caption,
        ),
        if (film.isSeries) ...[
          const SizedBox(height: AppSpacing.xl),
          const Text(AppStrings.episodesHeader, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.m),
          EpisodeGrid(
            count: count,
            selected: episodeIndex,
            onSelected: onEpisodeSelected,
          ),
        ],
      ],
    );
  }
}
