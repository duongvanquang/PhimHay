import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_durations.dart';
import '../common/app_radius.dart';
import '../common/app_spacing.dart';
import '../common/app_text_styles.dart';

/// Ô chọn một tập ("Tập 3"); tập đang xem được tô màu nhấn.
class EpisodeChip extends StatelessWidget {
  const EpisodeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.ml,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Text(
          label,
          style: AppTextStyles.small.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
