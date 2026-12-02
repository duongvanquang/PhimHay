import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/trailer/trailer_cubit.dart';
import '../blocs/trailer/trailer_state.dart';
import '../common/app_strings.dart';
import '../models/movie.dart';
import 'app_shimmer.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'skeletons/backdrop_card_skeleton.dart';
import 'trailer_video_view.dart';

/// Phần thân trang trailer theo [TrailerCubit]: khung chờ, lỗi (thử lại),
/// "không có trailer", hoặc trình phát.
class TrailerBody extends StatelessWidget {
  const TrailerBody({super.key, required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TrailerCubit, TrailerState>(
      builder: (context, state) {
        if (state.status.isLoading) {
          return const AppShimmer(child: BackdropCardSkeleton());
        }
        if (state.status.isFailure) {
          return ErrorView(
            message: state.errorMessage ?? AppStrings.empty,
            onRetry: context.read<TrailerCubit>().load,
          );
        }
        final video = state.video;
        if (video == null) {
          return const EmptyView(
            icon: Icons.videocam_off_outlined,
            message: AppStrings.noTrailer,
          );
        }
        return TrailerVideoView(video: video, description: movie.description);
      },
    );
  }
}
