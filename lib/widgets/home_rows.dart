import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../models/home_data.dart';
import '../pages/movie_detail_page.dart';
import '../repositories/film_catalog.dart';
import 'free_classics_row.dart';
import 'home_featured_banner.dart';
import 'movie_row.dart';
import 'viet_films_row.dart';

/// Nội dung trang chủ khi chưa lọc (sliver): banner nổi bật, phim kinh điển
/// miễn phí, phim Tết, phim Việt rồi các hàng phim theo nhóm.
class HomeRows extends StatelessWidget {
  const HomeRows({super.key, required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final featured = data.featured;
    final catalog = context.read<FilmCatalog>();
    return SliverMainAxisGroup(
      slivers: [
        if (featured != null)
          SliverToBoxAdapter(child: HomeFeaturedBanner(movie: featured)),
        const SliverToBoxAdapter(child: FreeClassicsRow()),
        // Phim Tết trọn bộ trên kênh YouTube của chính nghệ sĩ.
        SliverToBoxAdapter(
          child: VietFilmsRow(
            title: AppStrings.rowTetFilms,
            films: catalog.tetFilms,
          ),
        ),
        // Phim Việt Nam xem miễn phí (kênh YouTube chính thức), không cần TMDB.
        SliverToBoxAdapter(
          child: VietFilmsRow(
            title: AppStrings.rowVietFilms,
            films: catalog.vietFilms,
          ),
        ),
        SliverList.builder(
          itemCount: data.categories.length,
          itemBuilder: (context, index) => MovieRow(
            category: data.categories[index],
            onMovieTap: (movie, tag) =>
                MovieDetailPage.open(context, movie, tag),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }
}
