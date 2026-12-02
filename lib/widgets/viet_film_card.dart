import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_limits.dart';
import '../common/app_radius.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_text_styles.dart';
import '../models/viet_film.dart';
import '../pages/youtube_film_page.dart';
import 'broken_image.dart';

/// Thẻ một phim Việt: ảnh 16:9 + tên; bấm thì phát trọn phim trong app.
class VietFilmCard extends StatelessWidget {
  const VietFilmCard({super.key, required this.film});

  final VietFilm film;

  /// Chiều cao thẻ ở độ rộng [AppSizes.videoCardWidth] (ảnh + một dòng tên).
  static const double height =
      AppSizes.videoCardWidth / AppSizes.backdropAspectRatio +
      AppSizes.videoCardCaption;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => YoutubeFilmPage.open(context, film),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AspectRatio(
              aspectRatio: AppSizes.backdropAspectRatio,
              child: ColoredBox(
                color: AppColors.surface,
                child: Image.network(
                  film.thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const BrokenImage(),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            film.label,
            style: AppTextStyles.body,
            maxLines: AppLimits.singleLine,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
