import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_limits.dart';
import '../common/app_radius.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_viet_films.dart';
import '../models/viet_film.dart';
import '../pages/viet_films_page.dart';
import '../pages/youtube_film_page.dart';
import 'broken_image.dart';

/// Hàng "Phim Việt Nam xem miễn phí" trên trang chủ: [rowLimit] phim đầu
/// (thẻ ngang: ảnh 16:9 từ YouTube + tên) và nút "Xem tất cả".
/// Không cần TMDB nên vẫn hiện khi TMDB không tải được.
class VietFilmsRow extends StatelessWidget {
  const VietFilmsRow({super.key});

  /// Số phim hiện trên hàng ở trang chủ; còn lại xem ở "Xem tất cả".
  static const int rowLimit = 12;

  @override
  Widget build(BuildContext context) {
    final films = AppVietFilms.films.take(rowLimit).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.l,
            AppSpacing.xl,
            AppSpacing.l,
            AppSpacing.m,
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  AppStrings.rowVietFilms,
                  style: AppTextStyles.title,
                ),
              ),
              TextButton(
                onPressed: () => VietFilmsPage.open(context),
                child: const Text(AppStrings.seeAll),
              ),
            ],
          ),
        ),
        SizedBox(
          height: VietFilmCard.height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            itemCount: films.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.m),
            itemBuilder: (context, i) => SizedBox(
              width: AppSizes.videoCardWidth,
              child: VietFilmCard(film: films[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Thẻ một phim Việt: ảnh 16:9 + tên; bấm thì phát trọn phim trong app.
class VietFilmCard extends StatelessWidget {
  const VietFilmCard({super.key, required this.film});

  final VietFilm film;

  /// Chiều cao thẻ ở độ rộng [AppSizes.videoCardWidth] (ảnh + một dòng tên).
  static const double height =
      AppSizes.videoCardWidth / AppSizes.backdropAspectRatio +
      AppSpacing.xl * 2;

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
