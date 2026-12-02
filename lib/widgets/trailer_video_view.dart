import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../common/app_colors.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_text_styles.dart';
import '../models/video.dart';

/// Trình phát trailer YouTube (tự phát) cùng tên video và mô tả phim.
/// Là StatefulWidget vì giữ trình phát và đóng nó khi rời trang.
class TrailerVideoView extends StatefulWidget {
  const TrailerVideoView({
    super.key,
    required this.video,
    required this.description,
  });

  final Video video;

  /// Mô tả phim; rỗng thì không hiện.
  final String description;

  @override
  State<TrailerVideoView> createState() => _TrailerVideoViewState();
}

class _TrailerVideoViewState extends State<TrailerVideoView> {
  late final YoutubePlayerController _controller =
      YoutubePlayerController.fromVideoId(
        videoId: widget.video.key,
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
  Widget build(BuildContext context) {
    return ListView(
      children: [
        YoutubePlayer(
          controller: _controller,
          aspectRatio: AppSizes.backdropAspectRatio,
          backgroundColor: AppColors.textOnLight,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.video.name, style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.sm),
              if (widget.description.isNotEmpty)
                Text(widget.description, style: AppTextStyles.body),
            ],
          ),
        ),
      ],
    );
  }
}
