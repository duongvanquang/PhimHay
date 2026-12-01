import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../common/app_colors.dart';
import '../common/app_limits.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/viet_film.dart';

/// Phát TRỌN PHIM Việt Nam ngay trong app, bằng trình phát YouTube nhúng
/// (video do chủ sở hữu bản quyền đăng trên kênh chính thức).
class YoutubeFilmPage extends StatelessWidget {
  const YoutubeFilmPage({super.key, required this.film});

  final VietFilm film;

  static Future<void> open(BuildContext context, VietFilm film) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => YoutubeFilmPage(film: film)));

  /// Trình phát; test thay bằng widget giả (không có trình phát web trong test).
  @visibleForTesting
  static Widget Function(String youtubeId) playerBuilder = _defaultPlayer;

  @visibleForTesting
  static void resetPlayer() => playerBuilder = _defaultPlayer;

  static Widget _defaultPlayer(String youtubeId) =>
      _YoutubePlayerView(key: ValueKey(youtubeId), youtubeId: youtubeId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: ListView(
        children: [
          playerBuilder(film.youtubeId),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(film.label, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.vietFilmSource(film.channel),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Trình phát YouTube nhúng thật (gói youtube_player_iframe), tự phát ngay.
class _YoutubePlayerView extends StatefulWidget {
  const _YoutubePlayerView({super.key, required this.youtubeId});

  final String youtubeId;

  @override
  State<_YoutubePlayerView> createState() => _YoutubePlayerViewState();
}

class _YoutubePlayerViewState extends State<_YoutubePlayerView> {
  late final YoutubePlayerController _controller =
      YoutubePlayerController.fromVideoId(
        videoId: widget.youtubeId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          strictRelatedVideos: true,
          playsInline: true,
        ),
      );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => YoutubePlayer(
    controller: _controller,
    aspectRatio: AppSizes.backdropAspectRatio,
    backgroundColor: AppColors.textOnLight,
  );
}
