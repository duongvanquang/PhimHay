import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_text_styles.dart';
import '../models/genre.dart';

/// Một thể loại trong bảng chọn thể loại; bấm thì đóng bảng và trả [genre].
class GenreTile extends StatelessWidget {
  const GenreTile({super.key, required this.genre, required this.isSelected});

  final Genre genre;

  /// Thể loại đang lọc: chữ màu nhấn và dấu tích.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        genre.name,
        style: isSelected ? AppTextStyles.link : AppTextStyles.primary,
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.primary)
          : null,
      onTap: () => Navigator.of(context).pop(genre),
    );
  }
}
