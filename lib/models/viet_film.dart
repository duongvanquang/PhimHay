import 'package:equatable/equatable.dart';

import '../common/app_catalog_json.dart';
import '../common/app_json_keys.dart';
import '../common/app_http.dart';
import '../common/app_limits.dart';
import '../common/app_strings.dart';

/// Phim Việt Nam xem miễn phí HỢP PHÁP: bản trọn phim do chủ sở hữu bản quyền
/// đăng trên kênh YouTube chính thức ([channel]), phát ngay trong app bằng
/// trình phát YouTube. [year] null khi không rõ năm sản xuất. [tmdbId] có khi
/// phim có trên TMDB (để nút Play ở trang chi tiết phát trọn phim).
///
/// Phim bộ có [episodes]: mã YouTube từng tập theo thứ tự; [youtubeId] là
/// tập 1 (lấy ảnh đại diện).
class VietFilm extends Equatable {
  const VietFilm({
    required this.youtubeId,
    required this.title,
    required this.channel,
    this.year,
    this.tmdbId,
    this.episodes = const [],
  });

  /// Đọc một phim trong file JSON danh sách phim ([AppCatalogJson]);
  /// [channels]: khóa kênh → tên kênh. Phim bộ ghi "episodes" thay cho
  /// "youtubeId".
  factory VietFilm.fromJson(
    Map<String, Object?> json,
    Map<String, String> channels,
  ) {
    final episodes = List<String>.unmodifiable(
      (json[AppCatalogJson.episodes] as List<Object?>? ?? const []).cast(),
    );
    return VietFilm(
      youtubeId: json[AppCatalogJson.youtubeId] as String? ?? episodes.first,
      title: json[AppJsonKeys.title]! as String,
      channel: channels[json[AppCatalogJson.channel]]!,
      year: json[AppJsonKeys.year] as int?,
      tmdbId: json[AppCatalogJson.tmdbId] as int?,
      episodes: episodes,
    );
  }

  final String youtubeId;
  final String title;
  final String channel;
  final int? year;
  final int? tmdbId;
  final List<String> episodes;

  /// Phim bộ (nhiều tập).
  bool get isSeries => episodes.length > AppLimits.singleVideo;

  /// Các video phát lần lượt: các tập của phim bộ, hoặc một video phim lẻ.
  List<String> get videoIds => episodes.isEmpty ? [youtubeId] : episodes;

  /// Tên hiển thị: phim bộ "Tên · N tập"; phim lẻ "Tên (năm)", không rõ năm
  /// thì chỉ tên.
  String get label => isSeries
      ? AppStrings.seriesLabel(title, episodes.length)
      : year == null
      ? title
      : AppStrings.titleWithYear(title, year!);

  /// Ảnh đại diện 16:9 của video trên YouTube.
  String get thumbnailUrl => AppHttp.youtubeThumbnail(youtubeId);

  @override
  List<Object?> get props => [
    youtubeId,
    title,
    channel,
    year,
    tmdbId,
    episodes,
  ];
}
