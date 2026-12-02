import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/genres/genres_cubit.dart';
import '../blocs/genres/genres_state.dart';
import '../common/app_colors.dart';
import '../common/app_radius.dart';
import '../common/app_sizes.dart';
import '../common/app_spacing.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';
import '../models/genre.dart';
import 'error_view.dart';
import '../common/app_limits.dart';
import 'app_shimmer.dart';
import 'skeletons/text_lines_skeleton.dart';
import 'genre_tile.dart';

/// Bảng chọn thể loại trượt từ dưới lên, danh sách lấy bằng [GenresCubit].
/// Trả về thể loại được chọn, hoặc null nếu đóng bảng.
class GenrePickerSheet extends StatelessWidget {
  const GenrePickerSheet({super.key, this.selected});

  final Genre? selected;

  static Future<Genre?> show(BuildContext context, {Genre? selected}) {
    return showModalBottomSheet<Genre>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (_) => BlocProvider(
        create: (ctx) => GenresCubit(ctx.read())..load(),
        child: GenrePickerSheet(selected: selected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * AppSizes.sheetHeightRatio,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(AppStrings.chooseGenre, style: AppTextStyles.title),
            ),
            Expanded(
              child: BlocBuilder<GenresCubit, GenresState>(
                builder: (context, state) {
                  if (state.status.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: AppShimmer(
                        child: TextLinesSkeleton(
                          lines: AppLimits.skeletonGridItems,
                        ),
                      ),
                    );
                  }
                  if (state.status.isFailure) {
                    return ErrorView(
                      message: state.errorMessage ?? AppStrings.empty,
                      onRetry: context.read<GenresCubit>().load,
                    );
                  }
                  return ListView.builder(
                    itemCount: state.genres.length,
                    itemBuilder: (context, i) => GenreTile(
                      genre: state.genres[i],
                      isSelected: state.genres[i].id == selected?.id,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
