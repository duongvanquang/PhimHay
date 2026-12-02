import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_radius.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/avatar_action.dart';
import 'avatar_source_option.dart';

/// Bảng chọn cách đổi ảnh đại diện: Chụp ảnh / Chọn từ thư viện / Xóa ảnh.
/// Trả về lựa chọn, hoặc null nếu đóng bảng.
class AvatarSourceSheet extends StatelessWidget {
  const AvatarSourceSheet({super.key, required this.canRemove});

  /// Hiện nút "Xóa ảnh đại diện" khi người dùng đã có ảnh tự chọn.
  final bool canRemove;

  static Future<AvatarAction?> show(
    BuildContext context, {
    required bool canRemove,
  }) {
    return showModalBottomSheet<AvatarAction>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (_) => AvatarSourceSheet(canRemove: canRemove),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: Text(AppStrings.changeAvatar, style: AppTextStyles.title),
            ),
            AvatarSourceOption(
              icon: Icons.photo_camera_outlined,
              label: AppStrings.takePhoto,
              action: AvatarAction.camera,
            ),
            AvatarSourceOption(
              icon: Icons.photo_library_outlined,
              label: AppStrings.chooseFromLibrary,
              action: AvatarAction.gallery,
            ),
            if (canRemove)
              AvatarSourceOption(
                icon: Icons.delete_outline,
                label: AppStrings.removePhoto,
                action: AvatarAction.remove,
                color: AppColors.error,
              ),
          ],
        ),
      ),
    );
  }
}
