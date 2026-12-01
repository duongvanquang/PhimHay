import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/admin_repository.dart';

/// Tài khoản đang đăng nhập có phải chủ app (admin) không.
class AdminAccess extends Equatable {
  const AdminAccess({this.uid, this.isAdmin = false});

  final String? uid;
  final bool isAdmin;

  @override
  List<Object?> get props => [uid, isAdmin];
}

/// Theo dõi tài khoản đăng nhập để hiện / ẩn nút "Quản trị".
class AdminAccessCubit extends Cubit<AdminAccess> {
  AdminAccessCubit(
    this._repository, {
    required Stream<String?> userIds,
    String? initialUserId,
  }) : super(const AdminAccess()) {
    _users = userIds.listen(_check);
    _check(initialUserId);
  }

  final AdminRepository _repository;
  late final StreamSubscription<String?> _users;

  Future<void> _check(String? uid) async {
    if (isClosed) return;
    emit(AdminAccess(uid: uid));
    if (uid == null) return;
    final isAdmin = await _repository.isAdmin(uid);
    if (!isClosed && state.uid == uid) {
      emit(AdminAccess(uid: uid, isAdmin: isAdmin));
    }
  }

  @override
  Future<void> close() async {
    await _users.cancel();
    return super.close();
  }
}
