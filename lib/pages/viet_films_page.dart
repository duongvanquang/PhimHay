import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_viet_films.dart';
import '../common/app_limits.dart';
import '../common/app_sizes.dart';
import '../widgets/viet_film_card.dart';

/// "Xem tất cả" phim Việt Nam xem miễn phí: lưới 2 cột thẻ ngang.
class VietFilmsPage extends StatelessWidget {
  const VietFilmsPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const VietFilmsPage()));

  @override
  Widget build(BuildContext context) {
    const films = AppVietFilms.films;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(AppStrings.rowVietFilms, style: AppTextStyles.title),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          AppSpacing.sm,
          AppSpacing.l,
          AppSpacing.huge,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: AppLimits.vietFilmColumns,
          mainAxisSpacing: AppSpacing.m,
          crossAxisSpacing: AppSpacing.m,
          childAspectRatio: AppSizes.vietFilmTileAspectRatio,
        ),
        itemCount: films.length,
        itemBuilder: (context, i) => VietFilmCard(film: films[i]),
      ),
    );
  }
}
