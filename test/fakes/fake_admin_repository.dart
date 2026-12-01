import 'dart:async';

import 'package:flutter_2026/models/admin_order.dart';
import 'package:flutter_2026/services/admin_repository.dart';

/// Firestore giả cho trang Quản trị.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({this.admins = const {}, List<AdminOrder>? orders})
    : _orders = [...?orders];

  final Set<String> admins;
  final List<AdminOrder> _orders;
  final _changes = StreamController<List<AdminOrder>>.broadcast();

  final List<String> approved = [];
  final List<String> rejected = [];

  /// Lần duyệt / từ chối tới ném lỗi này.
  Object? failNext;

  @override
  Future<bool> isAdmin(String uid) async => admins.contains(uid);

  @override
  Stream<List<AdminOrder>> watchPending() async* {
    yield List.of(_orders);
    yield* _changes.stream;
  }

  Future<void> _handle(AdminOrder order, List<String> into) async {
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
    into.add(order.code);
    _orders.removeWhere((o) => o.code == order.code);
    _changes.add(List.of(_orders));
  }

  @override
  Future<void> approve(AdminOrder order, String adminUid) =>
      _handle(order, approved);

  @override
  Future<void> reject(AdminOrder order, String adminUid) =>
      _handle(order, rejected);
}
