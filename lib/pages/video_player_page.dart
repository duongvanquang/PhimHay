import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_limits.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/free_movie.dart';
import '../widgets/network_video_player.dart';
import '../widgets/video_box.dart';
import '../widgets/video_message.dart';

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
      NetworkVideoPlayer(key: ValueKey(uri), uri: uri, onFailed: onFailed);

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  int _index = AppLimits.firstIndex;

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
            const VideoBox(child: VideoMessage(AppStrings.playFailed))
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
