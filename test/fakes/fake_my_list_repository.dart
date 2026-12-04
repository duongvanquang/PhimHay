import 'dart:async';

import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/services/my_list_repository.dart';

/// Firestore giả trong bộ nhớ: mỗi tài khoản một danh sách, mới lưu đứng đầu.
class FakeMyListRepository implements MyListRepository {
  /// uid → phim đã lưu (mới lưu đứng đầu).
  final Map<String, List<Movie>> lists = {};

  /// '$uid/${movie.key}' → giờ lưu.
  final Map<String, DateTime> savedAt = {};

  /// Lần ghi tới ném lỗi này (giả lập mất quyền / lỗi Firebase / lỗi lạ).
  Object? failNext;

  final _changes = StreamController<String>.broadcast();

  /// Ghi sẵn danh sách của [uid].
  void seed(String uid, List<Movie> movies) {
    lists[uid] = [...movies];
    _changes.add(uid);
  }

  List<String> keysOf(String uid) => [
    for (final m in lists[uid] ?? const <Movie>[]) m.key,
  ];

  @override
  Stream<List<Movie>> watch(String uid) {
    StreamSubscription<String>? changes;
    late final StreamController<List<Movie>> controller;
    controller = StreamController<List<Movie>>(
      onListen: () {
        controller.add([...?lists[uid]]);
        changes = _changes.stream
            .where((changed) => changed == uid)
            .listen((_) => controller.add([...?lists[uid]]));
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> save(String uid, Movie movie, DateTime at) async {
    _throwIfFailing();
    lists[uid] = [
      movie,
      for (final m in lists[uid] ?? const <Movie>[])
        if (m.key != movie.key) m,
    ];
    savedAt['$uid/${movie.key}'] = at;
    _changes.add(uid);
  }

  @override
  Future<void> remove(String uid, String key) async {
    _throwIfFailing();
    lists[uid] = [
      for (final m in lists[uid] ?? const <Movie>[])
        if (m.key != key) m,
    ];
    _changes.add(uid);
  }

  @override
  Future<void> clear(String uid) async {
    _throwIfFailing();
    lists.remove(uid);
    savedAt.removeWhere((key, _) => key.startsWith('$uid/'));
    _changes.add(uid);
  }

  void _throwIfFailing() {
    final error = failNext;
    if (error == null) return;
    failNext = null;
    throw error;
  }
}
