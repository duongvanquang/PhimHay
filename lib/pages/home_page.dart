import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/home/home_cubit.dart';
import '../blocs/home/home_state.dart';
import '../common/app_colors.dart';
import '../common/app_strings.dart';
import '../models/home_filter.dart';
import '../widgets/genre_picker_sheet.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_content.dart';

/// Trang chủ: thanh tiêu đề + chip lọc + nội dung theo bộ lọc ([HomeCubit]).
/// Bấm lại chip đang chọn để bỏ lọc. Kéo xuống để tải lại.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onSearch});

  /// Bấm kính lúp trên thanh tiêu đề (chuyển sang tab Tìm kiếm).
  final VoidCallback? onSearch;

  /// Thứ tự chip trên thanh lọc.
  static const _chipFilters = [
    HomeFilter.tvSeries,
    HomeFilter.movies,
    HomeFilter.genre,
    HomeFilter.myList,
  ];

  Future<void> _onChipSelected(BuildContext context, int index) async {
    final cubit = context.read<HomeCubit>();
    final filter = _chipFilters[index];
    if (filter != HomeFilter.genre) {
      await cubit.selectFilter(filter);
      return;
    }
    final genre = await GenrePickerSheet.show(
      context,
      selected: cubit.state.genre,
    );
    if (genre != null) await cubit.selectGenre(genre);
  }

  List<String> _chipLabels(HomeState state) => [
    AppStrings.tvSeries,
    AppStrings.singleMovies,
    state.filter == HomeFilter.genre ? state.genre!.name : AppStrings.genre,
    AppStrings.myListFull,
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final selected = _chipFilters.indexOf(state.filter);
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: context.read<HomeCubit>().load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              HomeAppBar(
                filterLabels: _chipLabels(state),
                selectedFilter: selected.isNegative ? null : selected,
                onFilterSelected: (i) => _onChipSelected(context, i),
                onSearch: onSearch,
              ),
              HomeContent(state: state),
            ],
          ),
        );
      },
    );
  }
}
