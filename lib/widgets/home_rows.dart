import 'package:material_ui/material_ui.dart';

import '../common/app_spacing.dart';
import '../models/home_data.dart';
import '../pages/movie_detail_page.dart';
import 'free_classics_row.dart';
import 'home_featured_banner.dart';
import 'movie_row.dart';
import 'viet_films_row.dart';

/// Nội dung trang chủ khi chưa lọc (sliver): banner nổi bật, phim kinh điển
/// miễn phí, phim Việt rồi các hàng phim theo nhóm.
class HomeRows extends StatelessWidget {
  const HomeRows({super.key, required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final featured = data.featured;
    return SliverMainAxisGroup(
      slivers: [
        if (featured != null)
          SliverToBoxAdapter(child: HomeFeaturedBanner(movie: featured)),
        const SliverToBoxAdapter(child: FreeClassicsRow()),
        // Phim Việt Nam xem miễn phí (kênh YouTube chính thức), không cần TMDB.
        const SliverToBoxAdapter(child: VietFilmsRow()),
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
