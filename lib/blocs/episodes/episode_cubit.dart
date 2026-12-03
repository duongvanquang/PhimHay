import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/app_limits.dart';

/// Tập đang xem (chỉ số, tập 1 là [AppLimits.firstIndex]) của một phim có
/// [count] video. Phim lẻ: luôn là video đầu.
class EpisodeCubit extends Cubit<int> {
  EpisodeCubit({required this.count}) : super(AppLimits.firstIndex);

  final int count;

  /// Chọn tập [index]; tập không có thì giữ nguyên.
  void select(int index) {
    if (index >= AppLimits.firstIndex && index < count) emit(index);
  }

  /// Sang tập sau (khi phát hết tập); đang ở tập cuối thì giữ nguyên.
  void next() => select(state + AppLimits.episodeStep);
}
