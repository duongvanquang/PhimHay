import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_spacing.dart';
import '../common/app_text_styles.dart';
import '../common/app_limits.dart';
import '../common/app_sizes.dart';
import '../models/viet_film.dart';
import '../widgets/viet_film_card.dart';

/// "Xem tất cả" của một hàng phim Việt xem miễn phí ([title], [films]): lưới
/// 2 cột thẻ ngang.
class VietFilmsPage extends StatelessWidget {
  const VietFilmsPage({super.key, required this.title, required this.films});

  final String title;
  final List<VietFilm> films;

  static Future<void> open(
    BuildContext context, {
    required String title,
    required List<VietFilm> films,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => VietFilmsPage(title: title, films: films),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(title, style: AppTextStyles.title),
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
