import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_text_styles.dart';
import '../models/avatar_action.dart';

/// Một dòng trong bảng đổi ảnh đại diện; bấm thì đóng bảng và trả [action].
class AvatarSourceOption extends StatelessWidget {
  const AvatarSourceOption({
    super.key,
    required this.icon,
    required this.label,
    required this.action,
    this.color = AppColors.textPrimary,
  });

  final IconData icon;
  final String label;
  final AvatarAction action;

  /// Màu biểu tượng và chữ (đỏ cho "Xóa ảnh").
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: AppTextStyles.primary.copyWith(color: color)),
      onTap: () => Navigator.of(context).pop(action),
    );
  }
}
