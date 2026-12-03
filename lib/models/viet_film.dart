import 'package:equatable/equatable.dart';

import '../common/app_catalog_json.dart';
import '../common/app_json_keys.dart';
import '../common/app_http.dart';
import '../common/app_strings.dart';

/// Phim Việt Nam xem miễn phí HỢP PHÁP: bản trọn phim do chủ sở hữu bản quyền
/// đăng trên kênh YouTube chính thức ([channel]), phát ngay trong app bằng
/// trình phát YouTube. [year] null khi không rõ năm sản xuất. [tmdbId] có khi
/// phim có trên TMDB (để nút Play ở trang chi tiết phát trọn phim).
class VietFilm extends Equatable {
  const VietFilm({
    required this.youtubeId,
    required this.title,
    required this.channel,
    this.year,
    this.tmdbId,
  });

  /// Đọc một phim trong file JSON danh sách phim ([AppCatalogJson]);
  /// [channels]: khóa kênh → tên kênh.
  factory VietFilm.fromJson(
    Map<String, Object?> json,
    Map<String, String> channels,
  ) => VietFilm(
    youtubeId: json[AppCatalogJson.youtubeId]! as String,
    title: json[AppJsonKeys.title]! as String,
    channel: channels[json[AppCatalogJson.channel]]!,
    year: json[AppJsonKeys.year] as int?,
    tmdbId: json[AppCatalogJson.tmdbId] as int?,
  );

  final String youtubeId;
  final String title;
  final String channel;
  final int? year;
  final int? tmdbId;

  /// Tên hiển thị: "Tên (năm)", không rõ năm thì chỉ tên.
  String get label =>
      year == null ? title : AppStrings.titleWithYear(title, year!);

  /// Ảnh đại diện 16:9 của video trên YouTube.
  String get thumbnailUrl => AppHttp.youtubeThumbnail(youtubeId);

  @override
  List<Object?> get props => [youtubeId, title, channel, year, tmdbId];
}
