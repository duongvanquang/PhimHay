import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';

/// Một dòng thông tin chuyển khoản: nhãn nhỏ ở trên, giá trị ở dưới, nút chép
/// bên phải (giống Lumora). [strong] = tô màu nổi bật (nội dung chuyển khoản).
class BankInfoLine extends StatelessWidget {
  const BankInfoLine(
    this.label,
    this.value, {
    super.key,
    this.copy,
    this.copyTooltip = AppStrings.copy,
    this.strong = false,
  });

  final String label, value;

  /// Chữ được chép khi bấm nút; null = không có nút chép.
  final String? copy;
  final String copyTooltip;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final copy = this.copy;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: AppTextStyles.caption),
      subtitle: Text(
        value,
        style: strong
            ? AppTextStyles.title.copyWith(color: AppColors.primary)
            : AppTextStyles.body,
      ),
      trailing: copy == null
          ? null
          : IconButton(
              tooltip: copyTooltip,
              icon: const Icon(Icons.copy, color: AppColors.textSecondary),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: copy));
                if (context.mounted) {
                  AppMessages.show(context, AppStrings.copied);
                }
              },
            ),
    );
  }
}
