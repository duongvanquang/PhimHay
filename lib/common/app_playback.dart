import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../pages/trailer_page.dart';
import '../pages/video_player_page.dart';
import '../pages/youtube_film_page.dart';
import '../repositories/movie_source_repository.dart';
import 'app_messages.dart';
import 'app_strings.dart';
import 'app_viet_films.dart';

/// Quyết định nút Phát làm gì, dùng chung cho banner và trang chi tiết.
/// MỌI THỨ PHÁT NGAY TRONG APP, không mở web / app khác:
/// - Phim Việt có bản trọn phim trên kênh YouTube chính thức ([AppVietFilms])
///   → phát trọn phim bằng trình phát YouTube nhúng.
/// - Phim có bản hợp pháp miễn phí ([MovieSourceRepository]) → phát nguyên phim.
/// - Còn lại (phim sắp chiếu, phim mới còn bản quyền) → phát trailer.
class AppPlayback {
  AppPlayback._();

  /// "Xem phim" chỉ khi phim có thể có bản miễn phí (phim kinh điển).
  static String labelFor(Movie movie) =>
      AppVietFilms.forMovie(movie) != null ||
          MovieSourceRepository.mayHaveFreeVersion(movie)
      ? AppStrings.watchMovie
      : AppStrings.watchTrailer;

  static Future<void> play(BuildContext context, Movie movie) async {
    final vietFilm = AppVietFilms.forMovie(movie);
    if (vietFilm != null) return YoutubeFilmPage.open(context, vietFilm);
    if (!MovieSourceRepository.mayHaveFreeVersion(movie)) {
      // Phim sắp chiếu: chỉ có trailer. Phim mới đã ra: nói rõ vì sao chỉ có trailer.
      return TrailerPage.open(
        context,
        movie,
        note: movie.isUpcoming ? null : AppStrings.noFreeVersion,
      );
    }
    // Báo đang tìm (chỉ khi có Scaffold để hiện; thiếu cũng không làm hỏng nút Play).
    if (Scaffold.maybeOf(context) != null) {
      AppMessages.show(context, AppStrings.findingFreeVersion);
    }
    final sources = await context.read<MovieSourceRepository>().findFullMovies(
      movie,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (sources.isEmpty) {
      return TrailerPage.open(context, movie, note: AppStrings.noFreeVersion);
    }
    return VideoPlayerPage.open(context, sources: sources, title: movie.title);
  }

  static Future<void> openTrailer(BuildContext context, Movie movie) =>
      TrailerPage.open(context, movie);
}
