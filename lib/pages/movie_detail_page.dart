import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/movie_detail/movie_detail_cubit.dart';
import '../blocs/movie_detail/movie_detail_state.dart';
import '../common/app_colors.dart';
import '../models/movie.dart';
import '../widgets/movie_detail_header.dart';
import '../widgets/movie_detail_info.dart';
import '../widgets/similar_movies_grid.dart';

/// Trang chi tiết một bộ phim ([MovieDetailCubit]). Hiện ngay thông tin đã có,
/// rồi tải thêm thể loại, thời lượng, mô tả đầy đủ và phim tương tự.
class MovieDetailPage extends StatelessWidget {
  const MovieDetailPage({super.key, required this.heroTag});

  final String heroTag;

  /// Mở trang chi tiết của [movie]. [heroTag] phải trùng tag của poster vừa bấm.
  static Future<void> open(BuildContext context, Movie movie, String heroTag) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (ctx) => MovieDetailCubit(ctx.read(), movie)..load(),
          child: MovieDetailPage(heroTag: heroTag),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) => CustomScrollView(
          slivers: [
            MovieDetailHeader(movie: state.movie, heroTag: heroTag),
            SliverToBoxAdapter(child: MovieDetailInfo(state: state)),
            SimilarMoviesGrid(state: state),
          ],
        ),
      ),
    );
  }
}
