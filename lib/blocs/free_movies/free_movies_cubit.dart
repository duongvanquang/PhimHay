import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/app_config.dart';
import '../../common/app_limits.dart';
import '../../models/movie.dart';
import '../../repositories/movie_repository.dart';
import '../../services/api_exception.dart';

/// Phim kinh điển xem miễn phí: các phim đã hết bản quyền
/// ([AppConfig.freeClassicIds]) có bản phát hợp pháp ngay trong app.
/// Thông tin (tên tiếng Việt, poster) lấy từ TMDB.
///
/// Danh sách dài nên tải theo TRANG: [load] lấy trang đầu (hàng trên trang
/// chủ), [loadMore] lấy trang tiếp khi cuộn trang "Xem tất cả".
/// Phim nào tải lỗi thì bỏ phim đó; lỗi hết → danh sách rỗng (ẩn hàng).
class FreeMoviesCubit extends Cubit<List<Movie>> {
  FreeMoviesCubit(this._repository, {List<int>? ids})
    : _ids = ids ?? AppConfig.freeClassicIds,
      super(const []);

  final MovieRepository _repository;
  final List<int> _ids;

  /// Số phim mỗi trang (cũng là số phim trên hàng ở trang chủ).
  static const int pageSize = AppLimits.freeMoviesPageSize;

  /// Số phim tải cùng lúc (tránh gọi TMDB dồn dập).
  static const int batchSize = AppLimits.freeMoviesBatch;

  int _next = AppLimits.firstIndex;
  bool _loading = false;

  /// Còn phim chưa tải.
  bool get hasMore => _next < _ids.length;

  /// Đang tải một trang.
  bool get isLoading => _loading;

  /// Tải trang đầu.
  Future<void> load() => loadMore();

  /// Tải trang tiếp theo, theo từng đợt [batchSize] phim (xong đợt nào hiện
  /// đợt đó). Đang tải hoặc hết phim thì không làm gì.
  Future<void> loadMore() async {
    if (_loading || !hasMore || isClosed) return;
    _loading = true;
    final end = min(_next + pageSize, _ids.length);
    final page = _ids.sublist(_next, end);
    _next = end;
    try {
      for (
        var start = AppLimits.firstIndex;
        start < page.length;
        start += batchSize
      ) {
        final batch = await Future.wait([
          for (final id in page.skip(start).take(batchSize)) _loadOne(id),
        ]);
        if (isClosed) return;
        emit(List.unmodifiable([...state, ...batch.whereType<Movie>()]));
      }
    } finally {
      _loading = false;
    }
  }

  Future<Movie?> _loadOne(int id) async {
    try {
      return await _repository.loadDetails(Movie.placeholder(id));
    } on ApiException {
      return null;
    }
  }
}
