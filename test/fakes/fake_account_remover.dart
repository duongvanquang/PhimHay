import 'package:flutter_2026/services/account_remover.dart';

/// Firebase Auth giả: chạy [deleteData] cho [uid] rồi mới "xóa" tài khoản,
/// giống thứ tự của AuthService thật.
class FakeAccountRemover implements AccountRemover {
  FakeAccountRemover({this.uid = 'test-user', this.failWith});

  final String uid;

  /// Ném lỗi này thay vì xóa (giả lập phải đăng nhập lại, mất mạng...).
  final Object? failWith;

  int calls = 0;
  bool accountDeleted = false;

  @override
  Future<void> deleteAccount(
    Future<void> Function(String uid) deleteData,
  ) async {
    calls++;
    final error = failWith;
    if (error != null) throw error;
    await deleteData(uid);
    accountDeleted = true;
  }
}
