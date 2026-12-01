import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../common/app_viet_films.dart';
import '../widgets/viet_films_row.dart';

/// "Xem tất cả" phim Việt Nam xem miễn phí: lưới 2 cột thẻ ngang.
class VietFilmsPage extends StatelessWidget {
  const VietFilmsPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const VietFilmsPage()));

  /// Thẻ trong lưới: ảnh 16:9 + một dòng tên.
  static const double _tileAspectRatio = 1.25;
  static const int _columns = 2;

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
          crossAxisCount: _columns,
          mainAxisSpacing: AppSpacing.m,
          crossAxisSpacing: AppSpacing.m,
          childAspectRatio: _tileAspectRatio,
        ),
        itemCount: films.length,
        itemBuilder: (context, i) => VietFilmCard(film: films[i]),
      ),
    );
  }
}
