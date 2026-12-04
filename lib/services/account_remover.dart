/// Xóa tài khoản đang đăng nhập (bản thật: AuthService; test dùng bản giả).
abstract interface class AccountRemover {
  /// Chạy [deleteData] với uid hiện tại (lúc còn quyền ghi Firestore),
  /// xong mới xóa tài khoản. [deleteData] lỗi thì tài khoản được giữ nguyên.
  Future<void> deleteAccount(Future<void> Function(String uid) deleteData);
}
