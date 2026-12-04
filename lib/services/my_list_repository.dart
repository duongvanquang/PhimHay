import 'package:cloud_firestore/cloud_firestore.dart';

import '../common/app_strings.dart';
import '../common/app_logs.dart';
import '../common/app_firestore.dart';
import '../common/app_limits.dart';
import '../common/app_dates.dart';
import '../models/media_type.dart';
import '../models/movie.dart';

/// Không ghi được lên máy chủ (mất quyền, bị chặn, lỗi Firebase...).
class MyListSaveException implements Exception {
  const MyListSaveException(this.cause);

  final Object cause;

  @override
  String toString() => AppLogs.myListSaveException(cause);
}

/// Nơi lưu "Danh sách của tôi" của từng tài khoản. Test dùng bản giả.
abstract interface class MyListRepository {
  /// Phim tài khoản [uid] đã lưu, mới lưu đứng đầu. Phát lại mỗi khi đổi.
  Stream<List<Movie>> watch(String uid);

  /// Lưu [movie] vào danh sách của [uid]. Ném [MyListSaveException] khi lỗi.
  Future<void> save(String uid, Movie movie, DateTime savedAt);

  /// Bỏ phim có khóa [key] ([Movie.key]). Ném [MyListSaveException] khi lỗi.
  Future<void> remove(String uid, String key);

  /// Xóa toàn bộ danh sách của [uid] (khi xóa tài khoản).
  /// Ném [MyListSaveException] khi lỗi.
  Future<void> clear(String uid);
}

/// Bản thật trên Cloud Firestore: `users/{uid}/myList/{Movie.key}`.
/// Quy tắc bảo mật: firestore.rules (chỉ chủ tài khoản đọc / ghi).
class FirestoreMyListRepository implements MyListRepository {
  FirestoreMyListRepository({this._firestore});

  final FirebaseFirestore? _firestore;

  /// Lấy khi cần: chưa kết nối Firebase thì không ai đăng nhập được, nên
  /// không bao giờ chạm tới Firestore.
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _list(String uid) => _db
      .collection(AppFirestore.users)
      .doc(uid)
      .collection(AppFirestore.myList);

  @override
  Stream<List<Movie>> watch(String uid) =>
      _list(uid)
          .orderBy(AppFirestore.savedAt, descending: true)
          .snapshots()
          .map((snap) => [for (final d in snap.docs) ?fromData(d.data())]);

  @override
  Future<void> save(String uid, Movie movie, DateTime savedAt) =>
      _write(() => _list(uid).doc(movie.key).set(toData(movie, savedAt)));

  @override
  Future<void> remove(String uid, String key) =>
      _write(() => _list(uid).doc(key).delete());

  @override
  Future<void> clear(String uid) => _write(() async {
    final docs = (await _list(uid).get()).docs;
    for (var i = 0; i < docs.length; i += AppLimits.firestoreBatchWrites) {
      final batch = _db.batch();
      for (final doc in docs.skip(i).take(AppLimits.firestoreBatchWrites)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  });

  static Future<void> _write(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (e) {
      throw MyListSaveException(e);
    }
  }

  /// Phim → tài liệu. Ngày ra mắt chỉ lưu NGÀY (`yyyy-MM-dd`) để không lệch
  /// múi giờ; trường không có thì bỏ hẳn.
  static Map<String, Object?> toData(Movie movie, DateTime savedAt) {
    final release = movie.releaseDate;
    return {
      AppFirestore.id: movie.id,
      AppFirestore.mediaType: movie.mediaType.path,
      AppFirestore.title: movie.title,
      AppFirestore.originalTitle: ?movie.originalTitle,
      AppFirestore.description: movie.description,
      AppFirestore.rating: movie.rating,
      if (release != null) AppFirestore.releaseDate: AppDates.isoDay(release),
      AppFirestore.genres: movie.genres,
      AppFirestore.runtimeMinutes: ?movie.runtimeMinutes,
      AppFirestore.isAdult: movie.isAdult,
      AppFirestore.posterPath: ?movie.posterPath,
      AppFirestore.backdropPath: ?movie.backdropPath,
      AppFirestore.savedAt: Timestamp.fromDate(savedAt),
    };
  }

  /// Tài liệu → phim. Thiếu / sai mã, loại hoặc tên → null (bỏ phim đó).
  /// Trường phụ sai kiểu thì coi như không có.
  static Movie? fromData(Map<String, Object?> data) {
    final id = data[AppFirestore.id];
    final type = data[AppFirestore.mediaType];
    final title = data[AppFirestore.title];
    if (id is! int || title is! String) return null;
    if (type != MediaType.movie.path && type != MediaType.tv.path) return null;
    final release = data[AppFirestore.releaseDate];
    final rating = data[AppFirestore.rating];
    final genres = data[AppFirestore.genres];
    return Movie(
      id: id,
      mediaType: MediaType.fromName(type as String),
      title: title,
      originalTitle: _text(data[AppFirestore.originalTitle]),
      description: _text(data[AppFirestore.description]) ?? AppStrings.empty,
      rating: rating is num ? rating.toDouble() : AppLimits.noRating.toDouble(),
      releaseDate: release is String ? _parseDay(release) : null,
      genres: genres is List ? genres.whereType<String>().toList() : const [],
      runtimeMinutes: data[AppFirestore.runtimeMinutes] is int
          ? data[AppFirestore.runtimeMinutes] as int
          : null,
      isAdult: data[AppFirestore.isAdult] == true,
      posterPath: _text(data[AppFirestore.posterPath]),
      backdropPath: _text(data[AppFirestore.backdropPath]),
    );
  }

  static String? _text(Object? v) => v is String ? v : null;

  static DateTime? _parseDay(String s) {
    final d = DateTime.tryParse(s);
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }
}
