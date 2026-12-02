import 'package:material_ui/material_ui.dart';

import '../common/app_spacing.dart';
import '../common/app_text_styles.dart';

/// Dòng chữ giữa khung video (vd: không phát được).
class VideoMessage extends StatelessWidget {
  const VideoMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Text(text, textAlign: TextAlign.center, style: AppTextStyles.body),
    ),
  );
}
