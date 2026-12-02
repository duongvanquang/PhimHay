import '../common/app_tmdb_json.dart';

/// Một thể loại phim của TMDB, ví dụ id 28 = "Hành động".
class Genre {
  const Genre({required this.id, required this.name});

  factory Genre.fromJson(Map<String, dynamic> json) => Genre(
    id: json[AppTmdbJson.id] as int,
    name: json[AppTmdbJson.name] as String,
  );

  final int id;
  final String name;
}
