import 'package:material_ui/material_ui.dart';

import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_limits.dart';
import '../models/viet_film.dart';
import '../pages/viet_films_page.dart';
import 'viet_film_card.dart';

/// Hàng phim Việt xem miễn phí trên trang chủ ([title]: "Phim Việt Nam xem
/// miễn phí" hoặc "Phim Tết xem miễn phí"): [rowLimit] phim đầu của [films] (thẻ ngang: ảnh 16:9 từ YouTube + tên) và nút "Xem tất cả".
/// Không cần TMDB nên vẫn hiện khi TMDB không tải được.
class VietFilmsRow extends StatelessWidget {
  const VietFilmsRow({super.key, required this.title, required this.films});

  final String title;
  final List<VietFilm> films;

  /// Số phim hiện trên hàng ở trang chủ; còn lại xem ở "Xem tất cả".
  static const int rowLimit = AppLimits.vietFilmsRowLimit;

  @override
  Widget build(BuildContext context) {
    final shown = films.take(rowLimit).toList();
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
              Expanded(child: Text(title, style: AppTextStyles.title)),
              TextButton(
                onPressed: () =>
                    VietFilmsPage.open(context, title: title, films: films),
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
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.m),
            itemBuilder: (context, i) => SizedBox(
              width: AppSizes.videoCardWidth,
              child: VietFilmCard(film: shown[i]),
            ),
          ),
        ),
      ],
    );
  }
}
