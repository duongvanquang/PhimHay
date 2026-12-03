import 'dart:convert';

import 'package:flutter/services.dart';

import '../common/app_assets.dart';
import '../common/app_catalog_json.dart';
import '../common/app_json_keys.dart';
import '../models/media_type.dart';
import '../models/movie.dart';
import '../models/viet_film.dart';

/// Các phim xem miễn phí hợp pháp của app, đọc từ file JSON trong
/// `assets/data/` một lần lúc mở app (dữ liệu phim không viết trong code):
/// - [AppAssets.vietFilms]: phim Việt + phim Tết trên kênh YouTube của chủ sở
///   hữu bản quyền;
/// - [AppAssets.freeClassics]: phim kinh điển đã hết bản quyền (mã TMDB);
/// - [AppAssets.aiFilms]: phim làm bằng AI trên kênh YouTube của tác giả
///   (Việt, Trung Quốc, nước ngoài; chung một hàng);
/// - [AppAssets.cultivationSeries]: phim hoạt hình tu tiên trọn bộ (từng tập)
///   trên kênh YouTube chính thức của hãng làm phim.
///
/// Thêm / bớt phim: sửa file JSON. Cách chọn phim và ngày kiểm tra ghi ở trường
/// "note" của mỗi file và của từng kênh.
class FilmCatalog {
  const FilmCatalog({
    required this.vietFilms,
    required this.tetFilms,
    required this.freeClassicIds,
    required this.aiFilms,
    required this.cultivationSeries,
  });

  /// Đọc nội dung bốn file JSON ([AppAssets.vietFilms],
  /// [AppAssets.freeClassics], [AppAssets.aiFilms],
  /// [AppAssets.cultivationSeries]).
  factory FilmCatalog.fromJson({
    required String vietFilms,
    required String freeClassics,
    required String aiFilms,
    required String cultivationSeries,
  }) {
    final viet = jsonDecode(vietFilms) as Map<String, Object?>;
    final classics = jsonDecode(freeClassics) as Map<String, Object?>;
    final ai = jsonDecode(aiFilms) as Map<String, Object?>;
    final series = jsonDecode(cultivationSeries) as Map<String, Object?>;
    final tet = _youtubeFilms(viet, AppCatalogJson.tet);
    return FilmCatalog(
      vietFilms: List.unmodifiable([
        ..._youtubeFilms(viet, AppCatalogJson.films),
        ...tet,
      ]),
      tetFilms: tet,
      freeClassicIds: _tmdbIds(classics, AppCatalogJson.films),
      aiFilms: _youtubeFilms(ai, AppCatalogJson.films),
      cultivationSeries: _youtubeFilms(series, AppCatalogJson.films),
    );
  }

  /// Đọc từ assets của app (gọi một lần trước khi mở app).
  static Future<FilmCatalog> load(AssetBundle bundle) async =>
      FilmCatalog.fromJson(
        vietFilms: await bundle.loadString(AppAssets.vietFilms),
        freeClassics: await bundle.loadString(AppAssets.freeClassics),
        aiFilms: await bundle.loadString(AppAssets.aiFilms),
        cultivationSeries: await bundle.loadString(AppAssets.cultivationSeries),
      );

  /// Danh sách phim YouTube [key] của một file có "channels" (khóa kênh → tên).
  static List<VietFilm> _youtubeFilms(Map<String, Object?> file, String key) {
    final channels = <String, String>{
      for (final e
          in (file[AppCatalogJson.channels]! as Map<String, Object?>).entries)
        e.key: (e.value! as Map<String, Object?>)[AppJsonKeys.name]! as String,
    };
    return List.unmodifiable([
      for (final film in file[key]! as List<Object?>)
        VietFilm.fromJson(film! as Map<String, Object?>, channels),
    ]);
  }

  /// Mã TMDB của danh sách phim [key].
  static List<int> _tmdbIds(Map<String, Object?> file, String key) =>
      List.unmodifiable([
        for (final film in file[key]! as List<Object?>)
          (film! as Map<String, Object?>)[AppCatalogJson.tmdbId]! as int,
      ]);

  /// Mọi phim Việt (hàng "Phim Việt Nam xem miễn phí", "Xem tất cả", báo phim
  /// mới). Phim Tết ở cuối: trang chủ có hàng riêng ([tetFilms]) nên không lặp
  /// ở hàng phim Việt.
  final List<VietFilm> vietFilms;

  /// Phim Tết (hàng "Phim Tết xem miễn phí"), mới nhất trước.
  final List<VietFilm> tetFilms;

  /// Phim kinh điển đã hết bản quyền (mã TMDB), theo thứ tự hiện trên app.
  final List<int> freeClassicIds;

  /// Mọi phim làm bằng AI, chung một hàng "Phim làm bằng AI xem miễn phí":
  /// phim Việt trước, rồi phim AI Trung Quốc, rồi phim nước ngoài khác.
  final List<VietFilm> aiFilms;

  /// Phim hoạt hình tu tiên trọn bộ (hàng "Phim tu tiên xem trọn bộ").
  final List<VietFilm> cultivationSeries;

  /// Bản trọn phim Việt của [movie] (phim lẻ TMDB), hoặc null nếu không có.
  VietFilm? vietFilmFor(Movie movie) {
    if (movie.mediaType != MediaType.movie) return null;
    for (final film in vietFilms) {
      if (film.tmdbId == movie.id) return film;
    }
    return null;
  }
}
