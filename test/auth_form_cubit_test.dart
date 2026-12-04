import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/blocs/auth_form/auth_form_cubit.dart';
import 'package:flutter_2026/services/auth_failure.dart';
import 'package:flutter_2026/services/auth_service.dart';

/// AuthService giả: đăng nhập chỉ xong khi test gọi [finish].
class _SlowAuthService implements AuthService {
  final _signIn = Completer<void>();

  void finish() => _signIn.complete();

  void fail(AuthFailure failure) => _signIn.completeError(failure);

  @override
  Future<void> signInWithEmail(String email, String password) =>
      _signIn.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  // Trên máy thật: Firebase báo "đã đăng nhập" trước khi signIn trả về, nên
  // AuthGate đóng trang đăng nhập (cubit bị close) rồi cubit mới emit.
  group('Trang đăng nhập đóng trước khi đăng nhập xong', () {
    test('đăng nhập thành công sau khi close: không lỗi', () async {
      final auth = _SlowAuthService();
      final cubit = AuthFormCubit(auth);
      final signIn = cubit.signInWithEmail('a@b.vn', 'matkhau');
      await cubit.close();
      auth.finish();
      await expectLater(signIn, completes);
    });

    test('đăng nhập lỗi sau khi close: không lỗi', () async {
      final auth = _SlowAuthService();
      final cubit = AuthFormCubit(auth);
      final signIn = cubit.signInWithEmail('a@b.vn', 'matkhau');
      await cubit.close();
      auth.fail(const AuthFailure('Sai mật khẩu'));
      await expectLater(signIn, completes);
    });
  });

  test('Đăng nhập xong khi trang còn mở: báo thành công', () async {
    final auth = _SlowAuthService();
    final cubit = AuthFormCubit(auth);
    final signIn = cubit.signInWithEmail('a@b.vn', 'matkhau');
    expect(cubit.state.isBusy, isTrue);
    auth.finish();
    await signIn;
    expect(cubit.state.isSuccess, isTrue);
    await cubit.close();
  });
}
