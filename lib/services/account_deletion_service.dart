import '../common/app_strings.dart';
import 'account_remover.dart';
import 'auth_failure.dart';
import 'avatar_storage.dart';
import 'my_list_repository.dart';

/// Xóa tài khoản theo yêu cầu của người dùng (Google Play bắt buộc có trong app).
/// Xóa: danh sách phim đã lưu (Firestore), ảnh đại diện (trên máy), tài khoản
/// Firebase. Giữ lại hồ sơ giao dịch mua (premium / purchases / bankOrders) để
/// chống dùng lại giao dịch và đối soát — đã ghi trong hosting/privacy.html.
class AccountDeletionService {
  AccountDeletionService({
    required this._remover,
    required this._myList,
    required this._avatars,
  });

  final AccountRemover _remover;
  final MyListRepository _myList;
  final AvatarStorage _avatars;

  /// Ném [AuthFailure] (có câu tiếng Việt) khi không xóa được.
  Future<void> deleteAccount() => _remover.deleteAccount(_deleteData);

  Future<void> _deleteData(String uid) async {
    try {
      await _myList.clear(uid);
    } on MyListSaveException {
      throw const AuthFailure(AppStrings.deleteAccountFailed);
    }
    await _avatars.delete(uid);
  }
}
