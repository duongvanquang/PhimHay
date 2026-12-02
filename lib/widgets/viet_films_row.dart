import 'package:material_ui/material_ui.dart';

import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_viet_films.dart';
import '../common/app_limits.dart';
import '../pages/viet_films_page.dart';
import 'viet_film_card.dart';

/// Hàng "Phim Việt Nam xem miễn phí" trên trang chủ: [rowLimit] phim đầu
/// (thẻ ngang: ảnh 16:9 từ YouTube + tên) và nút "Xem tất cả".
/// Không cần TMDB nên vẫn hiện khi TMDB không tải được.
class VietFilmsRow extends StatelessWidget {
  const VietFilmsRow({super.key});

  /// Số phim hiện trên hàng ở trang chủ; còn lại xem ở "Xem tất cả".
  static const int rowLimit = AppLimits.vietFilmsRowLimit;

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
