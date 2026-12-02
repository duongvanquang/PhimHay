import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../common/app_colors.dart';
import '../common/app_sizes.dart';
import 'video_box.dart';

/// Trình phát video thật (gói video_player): chạm để dừng / phát, kéo thanh
/// tiến trình để tua. Lỗi (lúc mở hoặc giữa chừng) → báo [onFailed] một lần.
class NetworkVideoPlayer extends StatefulWidget {
  const NetworkVideoPlayer({
    super.key,
    required this.uri,
    required this.onFailed,
  });

  final Uri uri;
  final VoidCallback onFailed;

  @override
  State<NetworkVideoPlayer> createState() => _NetworkVideoPlayerState();
}

class _NetworkVideoPlayerState extends State<NetworkVideoPlayer> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(widget.uri);
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
    _controller.initialize().then((_) {
      if (mounted) _controller.play();
    }, onError: (Object _) => _report());
  }

  void _report() {
    if (_reported || !mounted) return;
    _reported = true;
    widget.onFailed();
  }

  void _refresh() {
    if (!mounted) return;
    if (_controller.value.hasError) return _report();
    setState(() {});
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _toggle() {
    final value = _controller.value;
    value.isPlaying ? _controller.pause() : _controller.play();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.value;
    if (!value.isInitialized || value.hasError) {
      return const VideoBox(child: Center(child: CircularProgressIndicator()));
    }
    return VideoBox(
      aspectRatio: value.aspectRatio,
      child: GestureDetector(
        onTap: _toggle,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller),
            if (value.isBuffering) const CircularProgressIndicator(),
            if (!value.isPlaying && !value.isBuffering)
              const Icon(
                Icons.play_circle_fill,
                size: AppSizes.iconXxl,
                color: AppColors.light,
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
