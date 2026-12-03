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
/// - [AppAssets.freeClassics]: phim kinh điển đã hết bản quyền (mã TMDB).
///
/// Thêm / bớt phim: sửa file JSON. Cách chọn phim và ngày kiểm tra ghi ở trường
/// "note" của mỗi file và của từng kênh.
class FilmCatalog {
  const FilmCatalog({
    required this.vietFilms,
    required this.tetFilms,
    required this.freeClassicIds,
  });

  /// Đọc nội dung hai file JSON ([AppAssets.vietFilms], [AppAssets.freeClassics]).
  factory FilmCatalog.fromJson({
    required String vietFilms,
    required String freeClassics,
  }) {
    final viet = jsonDecode(vietFilms) as Map<String, Object?>;
    final channels = <String, String>{
      for (final e
          in (viet[AppCatalogJson.channels]! as Map<String, Object?>).entries)
        e.key: (e.value! as Map<String, Object?>)[AppJsonKeys.name]! as String,
    };
    List<VietFilm> films(String key) => List.unmodifiable([
      for (final film in viet[key]! as List<Object?>)
        VietFilm.fromJson(film! as Map<String, Object?>, channels),
    ]);
    final tet = films(AppCatalogJson.tet);
    final classics = jsonDecode(freeClassics) as Map<String, Object?>;
    return FilmCatalog(
      vietFilms: List.unmodifiable([...films(AppCatalogJson.films), ...tet]),
      tetFilms: tet,
      freeClassicIds: List.unmodifiable([
        for (final film in classics[AppCatalogJson.films]! as List<Object?>)
          (film! as Map<String, Object?>)[AppCatalogJson.tmdbId]! as int,
      ]),
    );
  }

  /// Đọc từ assets của app (gọi một lần trước khi mở app).
  static Future<FilmCatalog> load(AssetBundle bundle) async =>
      FilmCatalog.fromJson(
        vietFilms: await bundle.loadString(AppAssets.vietFilms),
        freeClassics: await bundle.loadString(AppAssets.freeClassics),
      );

  /// Mọi phim Việt (hàng "Phim Việt Nam xem miễn phí", "Xem tất cả", báo phim
  /// mới). Phim Tết ở cuối: trang chủ có hàng riêng ([tetFilms]) nên không lặp
  /// ở hàng phim Việt.
  final List<VietFilm> vietFilms;

  /// Phim Tết (hàng "Phim Tết xem miễn phí"), mới nhất trước.
  final List<VietFilm> tetFilms;

  /// Phim kinh điển đã hết bản quyền (mã TMDB), theo thứ tự hiện trên app.
  final List<int> freeClassicIds;

  /// Bản trọn phim Việt của [movie] (phim lẻ TMDB), hoặc null nếu không có.
  VietFilm? vietFilmFor(Movie movie) {
    if (movie.mediaType != MediaType.movie) return null;
    for (final film in vietFilms) {
      if (film.tmdbId == movie.id) return film;
    }
    return null;
  }
}
