import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../common/app_colors.dart';
import '../common/app_sizes.dart';

/// Trình phát YouTube nhúng thật (gói youtube_player_iframe), tự phát ngay.
/// Đổi [youtubeId] (sang tập khác) thì phát video mới trong cùng trình phát;
/// phát hết video thì gọi [onEnded].
class EmbeddedYoutubePlayer extends StatefulWidget {
  const EmbeddedYoutubePlayer({
    super.key,
    required this.youtubeId,
    this.onEnded,
  });

  final String youtubeId;
  final VoidCallback? onEnded;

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

  late final StreamSubscription<YoutubePlayerValue> _states;
  PlayerState _lastState = PlayerState.unknown;

  @override
  void initState() {
    super.initState();
    _states = _controller.listen(_onValue);
  }

  /// Báo hết video một lần mỗi khi trình phát chuyển sang "đã phát hết".
  void _onValue(YoutubePlayerValue value) {
    final state = value.playerState;
    if (state == PlayerState.ended && _lastState != PlayerState.ended) {
      widget.onEnded?.call();
    }
    _lastState = state;
  }

  @override
  void didUpdateWidget(EmbeddedYoutubePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.youtubeId != widget.youtubeId) {
      _controller.loadVideoById(videoId: widget.youtubeId);
    }
  }

  @override
  void dispose() {
    _states.cancel();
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
