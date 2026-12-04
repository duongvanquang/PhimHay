/// Mã lỗi Firebase Auth (`FirebaseAuthException.code`) — do Firebase đặt.
class AppAuthErrorCodes {
  AppAuthErrorCodes._();

  static const String invalidEmail = 'invalid-email';
  static const String userDisabled = 'user-disabled';
  static const String userNotFound = 'user-not-found';
  static const String wrongPassword = 'wrong-password';
  static const String invalidCredential = 'invalid-credential';
  static const String emailAlreadyInUse = 'email-already-in-use';
  static const String weakPassword = 'weak-password';
  static const String accountExistsWithDifferentCredential =
      'account-exists-with-different-credential';
  static const String tooManyRequests = 'too-many-requests';
  static const String networkRequestFailed = 'network-request-failed';
  static const String operationNotAllowed = 'operation-not-allowed';
  static const String requiresRecentLogin = 'requires-recent-login';
}
