import 'package:material_ui/material_ui.dart';

import '../common/app_limits.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import 'episode_chip.dart';

/// Danh sách [count] tập của phim bộ ("Tập 1", "Tập 2"...); tập [selected]
/// đang xem. Bấm tập nào thì gọi [onSelected] với chỉ số tập đó.
class EpisodeGrid extends StatelessWidget {
  const EpisodeGrid({
    super.key,
    required this.count,
    required this.selected,
    required this.onSelected,
  });

  final int count;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (var i = AppLimits.firstIndex; i < count; i++)
          EpisodeChip(
            label: AppStrings.episode(i + AppLimits.firstEpisodeNumber),
            selected: i == selected,
            onTap: () => onSelected(i),
          ),
      ],
    );
  }
}
