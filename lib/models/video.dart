import '../common/app_strings.dart';
import '../common/app_tmdb.dart';
import '../common/app_tmdb_json.dart';

/// Một video của phim trên TMDB (trailer, teaser...). Hiện chỉ dùng video YouTube.
class Video {
  const Video({
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    required this.isOfficial,
    required this.language,
  });

  factory Video.fromJson(Map<String, dynamic> json) => Video(
    key: json[AppTmdbJson.videoKey] as String? ?? AppStrings.empty,
    name: json[AppTmdbJson.videoName] as String? ?? AppStrings.empty,
    site: json[AppTmdbJson.videoSite] as String? ?? AppStrings.empty,
    type: json[AppTmdbJson.videoType] as String? ?? AppStrings.empty,
    isOfficial: json[AppTmdbJson.videoOfficial] as bool? ?? false,
    language: json[AppTmdbJson.videoLanguage] as String? ?? AppStrings.empty,
  );

  /// Mã video trên YouTube (phần sau `watch?v=`).
  final String key;
  final String name;
  final String site;
  final String type;
  final bool isOfficial;
  final String language;

  bool get isYouTube => site == AppTmdb.siteYouTube && key.isNotEmpty;
  bool get isTrailer => type == AppTmdb.typeTrailer;
  bool get isTeaser => type == AppTmdb.typeTeaser;
}
