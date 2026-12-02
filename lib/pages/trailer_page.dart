import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/trailer/trailer_cubit.dart';
import '../common/app_colors.dart';
import '../common/app_limits.dart';
import '../common/app_spacing.dart';
import '../common/app_text_styles.dart';
import '../models/movie.dart';
import '../widgets/notice_banner.dart';
import '../widgets/trailer_body.dart';

/// Trang phát trailer của phim (video YouTube tìm bằng [TrailerCubit]), tự phát.
class TrailerPage extends StatelessWidget {
  const TrailerPage({super.key, required this.movie, this.note});

  final Movie movie;

  /// Dòng ghi chú trên cùng (vd: "Phim chưa có bản xem miễn phí trong app").
  final String? note;

  static Future<void> open(BuildContext context, Movie movie, {String? note}) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (ctx) => TrailerCubit(ctx.read(), movie)..load(),
          child: TrailerPage(movie: movie, note: note),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          movie.title,
          style: AppTextStyles.title,
          maxLines: AppLimits.singleLine,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          if (note != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.sm,
              ),
              child: NoticeBanner(message: note!),
            ),
          Expanded(child: TrailerBody(movie: movie)),
        ],
      ),
    );
  }
}
