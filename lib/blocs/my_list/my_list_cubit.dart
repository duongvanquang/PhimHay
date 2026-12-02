import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/movie.dart';
import '../../services/my_list_repository.dart';

/// "Danh sách của tôi": các phim tài khoản đang đăng nhập đã lưu, phim mới lưu
/// đứng đầu. Lưu trên máy chủ theo tài khoản ([MyListRepository]): tắt app,
/// cài lại hay đổi máy vẫn còn. Đăng xuất / đổi tài khoản → về rỗng ngay rồi tải
/// danh sách của tài khoản mới.
class MyListCubit extends Cubit<List<Movie>> {
  MyListCubit({
    required this._repository,
    required Stream<String?> userIds,
    String? initialUserId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const []) {
    _users = userIds.listen(_onUser);
    _onUser(initialUserId);
  }

  final MyListRepository _repository;
  final DateTime Function() _clock;
  late final StreamSubscription<String?> _users;
  StreamSubscription<List<Movie>>? _list;

  /// Tài khoản đang đăng nhập (null = chưa đăng nhập).
  String? _uid;

  /// Danh sách máy chủ gửi về lần gần nhất (để trả lại khi ghi lỗi).
  List<Movie> _remote = const [];

  bool contains(Movie movie) => state.any((m) => m.key == movie.key);

  /// Lưu / bỏ lưu [movie]: giao diện đổi ngay rồi mới ghi lên máy chủ.
  /// Trả false khi không ghi được (chưa đăng nhập, mất quyền, lỗi...) — danh
  /// sách đã được trả lại như máy chủ đang có.
  Future<bool> toggle(Movie movie) async {
    final uid = _uid;
    if (uid == null) return false;
    final saved = contains(movie);
    // Phim chưa tải xong thông tin (vd mở từ thông báo: chưa có tên, poster,
    // ngày ra mắt) thì không lưu, tránh thẻ trống nằm mãi trong danh sách.
    if (!saved && movie.title.isEmpty) return false;
    emit(
      saved
          ? state.where((m) => m.key != movie.key).toList()
          : [movie, ...state],
    );
    try {
      if (saved) {
        await _repository.remove(uid, movie.key);
      } else {
        await _repository.save(uid, movie, _clock());
      }
      return true;
    } on Object {
      if (!isClosed && uid == _uid) emit(_remote);
      return false;
    }
  }

  void _onUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    unawaited(_list?.cancel());
    _list = null;
    _remote = const [];
    // Không để phim của tài khoản trước hiện cho tài khoản sau. Luôn báo ra
    // ngoài (danh sách mới, kể cả khi đang rỗng) để bộ điều phối hủy nhắc còn
    // treo của tài khoản cũ.
    emit(<Movie>[]);
    if (uid == null) return;
    _list = _repository.watch(uid).listen(
      (movies) {
        if (isClosed || uid != _uid) return;
        _remote = movies;
        emit(movies);
      },
      // Không tải được (mất quyền...): giữ nguyên danh sách đang hiện.
      onError: (Object _) {},
    );
  }

  @override
  Future<void> close() async {
    await _users.cancel();
    await _list?.cancel();
    return super.close();
  }
}
