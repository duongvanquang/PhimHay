import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../common/app_colors.dart';
import '../common/app_sizes.dart';

/// Trình phát YouTube nhúng thật (gói youtube_player_iframe), tự phát ngay.
class EmbeddedYoutubePlayer extends StatefulWidget {
  const EmbeddedYoutubePlayer({super.key, required this.youtubeId});

  final String youtubeId;

  @override
  State<EmbeddedYoutubePlayer> createState() => _EmbeddedYoutubePlayerState();
}

class _EmbeddedYoutubePlayerState extends State<EmbeddedYoutubePlayer> {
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
