import '../common/app_auth_error_codes.dart';
import '../common/app_strings.dart';
import '../common/validators.dart';

/// Đổi mã lỗi của Firebase Auth thành câu tiếng Việt (lấy từ AppStrings).
class AuthErrorMessages {
  AuthErrorMessages._();

  static String fromCode(String code) {
    switch (code) {
      case AppAuthErrorCodes.invalidEmail:
        return AppStrings.emailInvalid;
      case AppAuthErrorCodes.userDisabled:
        return AppStrings.accountDisabled;
      case AppAuthErrorCodes.userNotFound:
      case AppAuthErrorCodes.wrongPassword:
      case AppAuthErrorCodes.invalidCredential:
        return AppStrings.wrongCredentials;
      case AppAuthErrorCodes.emailAlreadyInUse:
        return AppStrings.emailInUse;
      case AppAuthErrorCodes.weakPassword:
        return AppStrings.passwordTooShort(Validators.minPasswordLength);
      case AppAuthErrorCodes.accountExistsWithDifferentCredential:
        return AppStrings.accountExistsOtherMethod;
      case AppAuthErrorCodes.tooManyRequests:
        return AppStrings.tooManyAttempts;
      case AppAuthErrorCodes.networkRequestFailed:
        return AppStrings.noNetwork;
      case AppAuthErrorCodes.operationNotAllowed:
        return AppStrings.signInMethodDisabled;
      case AppAuthErrorCodes.requiresRecentLogin:
        return AppStrings.deleteAccountNeedsRelogin;
      default:
        return AppStrings.unknownError(code);
    }
  }
}
