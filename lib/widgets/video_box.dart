import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_sizes.dart';

/// Khung đen tỉ lệ màn ảnh rộng cho trình phát / thông báo.
class VideoBox extends StatelessWidget {
  const VideoBox({super.key, required this.child, this.aspectRatio});

  final Widget child;
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspectRatio ?? AppSizes.backdropAspectRatio,
    child: ColoredBox(color: AppColors.textOnLight, child: child),
  );
}
