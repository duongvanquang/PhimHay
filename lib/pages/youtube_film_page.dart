import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/episodes/episode_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_limits.dart';
import '../common/app_text_styles.dart';
import '../models/viet_film.dart';
import '../widgets/embedded_youtube_player.dart';
import '../widgets/youtube_film_details.dart';

/// Phát TRỌN PHIM ngay trong app, bằng trình phát YouTube nhúng (video do chủ
/// sở hữu bản quyền đăng trên kênh chính thức). Phim bộ: phát từ tập 1, chọn
/// tập ở danh sách tập, hết tập thì tự sang tập sau.
class YoutubeFilmPage extends StatelessWidget {
  const YoutubeFilmPage({super.key, required this.film});

  final VietFilm film;

  static Future<void> open(BuildContext context, VietFilm film) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => YoutubeFilmPage(film: film)));

  /// Trình phát video [youtubeId], gọi [onEnded] khi phát hết; test thay bằng
  /// widget giả (không có trình phát web trong test).
  @visibleForTesting
  static Widget Function(String youtubeId, VoidCallback onEnded) playerBuilder =
      _defaultPlayer;

  @visibleForTesting
  static void resetPlayer() => playerBuilder = _defaultPlayer;

  static Widget _defaultPlayer(String youtubeId, VoidCallback onEnded) =>
      EmbeddedYoutubePlayer(youtubeId: youtubeId, onEnded: onEnded);

  @override
  Widget build(BuildContext context) {
    final videoIds = film.videoIds;
    return BlocProvider(
      create: (_) => EpisodeCubit(count: videoIds.length),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: Text(
            film.title,
            style: AppTextStyles.title,
            maxLines: AppLimits.singleLine,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // Trình phát đứng yên ở trên; thông tin + danh sách tập cuộn bên dưới.
        body: BlocBuilder<EpisodeCubit, int>(
          builder: (context, index) {
            final episodes = context.read<EpisodeCubit>();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                playerBuilder(videoIds[index], episodes.next),
                Expanded(
                  child: YoutubeFilmDetails(
                    film: film,
                    episodeIndex: index,
                    onEpisodeSelected: episodes.select,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
