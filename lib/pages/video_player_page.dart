import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../common/app_colors.dart';
import '../common/app_limits.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/free_movie.dart';

/// Phát NGUYÊN PHIM ngay trong app (bản hợp pháp, vd: phim public domain trên
/// Internet Archive / Wikimedia Commons). Không mở web hay app khác.
///
/// Có nhiều [sources]: bản đang phát bị lỗi (mạng chặn máy chủ, máy không giải
/// mã được) thì tự chuyển sang bản sau; hết bản thì báo không phát được.
class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({
    super.key,
    required this.sources,
    required this.title,
  });

  final List<FreeMovie> sources;
  final String title;

  static Future<void> open(
    BuildContext context, {
    required List<FreeMovie> sources,
    required String title,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => VideoPlayerPage(sources: sources, title: title),
    ),
  );

  /// Trình phát của một link; gọi `onFailed` khi không phát được.
  /// Test thay bằng widget giả (không có video thật trong test).
  @visibleForTesting
  static Widget Function(Uri uri, VoidCallback onFailed) playerBuilder =
      _defaultPlayer;

  @visibleForTesting
  static void resetPlayer() => playerBuilder = _defaultPlayer;

  static Widget _defaultPlayer(Uri uri, VoidCallback onFailed) =>
      _NetworkPlayer(key: ValueKey(uri), uri: uri, onFailed: onFailed);

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  int _index = 0;

  /// Chỉ chuyển khi đúng bản đang phát báo lỗi (bản cũ báo trễ thì bỏ qua).
  void _failed(int index) {
    if (mounted && index == _index) setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    final index = _index;
    final source = index < widget.sources.length ? widget.sources[index] : null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          widget.title,
          style: AppTextStyles.title,
          maxLines: AppLimits.singleLine,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        children: [
          if (source == null)
            const _VideoBox(child: _VideoMessage(AppStrings.playFailed))
          else ...[
            VideoPlayerPage.playerBuilder(source.uri, () => _failed(index)),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Text(
                AppStrings.publicDomainSource(source.site.label),
                style: AppTextStyles.caption,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Khung đen tỉ lệ màn ảnh rộng cho trình phát / thông báo.
class _VideoBox extends StatelessWidget {
  const _VideoBox({required this.child, this.aspectRatio});

  final Widget child;
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspectRatio ?? AppSizes.backdropAspectRatio,
    child: ColoredBox(color: AppColors.textOnLight, child: child),
  );
}

class _VideoMessage extends StatelessWidget {
  const _VideoMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Text(text, textAlign: TextAlign.center, style: AppTextStyles.body),
    ),
  );
}

/// Trình phát video thật (gói video_player): chạm để dừng / phát, kéo thanh
/// tiến trình để tua. Lỗi (lúc mở hoặc giữa chừng) → báo [onFailed] một lần.
class _NetworkPlayer extends StatefulWidget {
  const _NetworkPlayer({super.key, required this.uri, required this.onFailed});

  final Uri uri;
  final VoidCallback onFailed;

  @override
  State<_NetworkPlayer> createState() => _NetworkPlayerState();
}

class _NetworkPlayerState extends State<_NetworkPlayer> {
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
      return const _VideoBox(child: Center(child: CircularProgressIndicator()));
    }
    return _VideoBox(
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
