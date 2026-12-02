import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/my_list/my_list_cubit.dart';
import '../common/app_hero_tags.dart';
import '../common/app_my_list.dart';
import '../common/app_playback.dart';
import '../models/movie.dart';
import '../pages/movie_detail_page.dart';
import 'featured_banner.dart';

/// Banner phim nổi bật ở trang chủ: nút Phát, Danh sách (đổi theo
/// [MyListCubit]) và Thông tin.
class HomeFeaturedBanner extends StatelessWidget {
  const HomeFeaturedBanner({super.key, required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyListCubit, List<Movie>>(
      builder: (context, _) => FeaturedBanner(
        movie: movie,
        inMyList: context.read<MyListCubit>().contains(movie),
        onPlay: () => AppPlayback.play(context, movie),
        onToggleMyList: () => AppMyList.toggle(context, movie),
        onInfo: () =>
            MovieDetailPage.open(context, movie, AppHeroTags.featured),
      ),
    );
  }
}
