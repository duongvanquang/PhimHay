import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/services/account_deletion_service.dart';
import 'package:flutter_2026/services/auth_failure.dart';
import 'package:flutter_2026/services/avatar_storage.dart';
import 'package:flutter_2026/services/my_list_repository.dart';
import 'package:flutter_2026/widgets/account_sheet.dart';
import 'package:flutter_2026/widgets/delete_account_dialog.dart';

import 'fakes/fake_account_remover.dart';
import 'fakes/fake_my_list_repository.dart';
import 'helpers/test_app.dart';

const _movie = Movie(id: 1, title: 'Phim', description: '', rating: 7);

void main() {
  group('AccountDeletionService', () {
    late Directory base;
    late AvatarStorage avatars;
    late FakeMyListRepository myList;

    setUp(() async {
      base = await Directory.systemTemp.createTemp('delete_account_test');
      avatars = AvatarStorage(baseDirectory: () async => base);
      myList = FakeMyListRepository()
        ..seed('u1', [_movie])
        ..seed('u2', [_movie]);
      final photo = await File('${base.path}/p.jpg').writeAsBytes([1]);
      await avatars.save('u1', photo.path);
      await avatars.save('u2', photo.path);
    });

    tearDown(() => base.delete(recursive: true));

    test(
      'Xóa danh sách phim + ảnh của đúng tài khoản, rồi xóa tài khoản',
      () async {
        final remover = FakeAccountRemover(uid: 'u1');
        final service = AccountDeletionService(
          remover: remover,
          myList: myList,
          avatars: avatars,
        );

        await service.deleteAccount();

        expect(remover.accountDeleted, isTrue);
        expect(myList.keysOf('u1'), isEmpty);
        expect(await avatars.load('u1'), isNull);
        // Tài khoản khác không bị đụng tới.
        expect(myList.keysOf('u2'), [_movie.key]);
        expect(await avatars.load('u2'), isNotNull);
      },
    );

    test(
      'Xóa dữ liệu lỗi: báo lỗi tiếng Việt và KHÔNG xóa tài khoản',
      () async {
        final remover = FakeAccountRemover(uid: 'u1');
        myList.failNext = const MyListSaveException('permission-denied');
        final service = AccountDeletionService(
          remover: remover,
          myList: myList,
          avatars: avatars,
        );

        await expectLater(
          service.deleteAccount(),
          throwsA(
            isA<AuthFailure>().having(
              (e) => e.message,
              'message',
              AppStrings.deleteAccountFailed,
            ),
          ),
        );
        expect(remover.accountDeleted, isFalse);
        expect(await avatars.load('u1'), isNotNull);
      },
    );
  });

  group('Nút Xóa tài khoản', () {
    Future<void> openDialog(WidgetTester tester) async {
      final button = find.text(AppStrings.deleteAccount);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    /// Bấm "Xóa vĩnh viễn". Xóa ảnh đại diện là thao tác file thật, nhiều
    /// bước (tạo thư mục, đọc thư mục): mỗi bước cần một lượt chạy thời gian
    /// thật (runAsync) rồi pump để code chạy tiếp.
    Future<void> confirmDelete(WidgetTester tester) async {
      await tester.tap(find.text(AppStrings.deleteAccountConfirm));
      for (var step = 0; step < 5; step++) {
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
      }
      await tester.pumpAndSettle();
    }

    testWidgets('Hỏi xác nhận; bấm Hủy thì không xóa gì', (tester) async {
      useIphoneSize(tester);
      final remover = FakeAccountRemover();
      await tester.pumpWidget(
        testApp(const Scaffold(body: AccountSheet()), accountRemover: remover),
      );
      await tester.pumpAndSettle();

      await openDialog(tester);
      expect(find.byType(DeleteAccountDialog), findsOneWidget);
      expect(find.text(AppStrings.deleteAccountMessage), findsOneWidget);

      await tester.tap(find.text(AppStrings.cancel));
      await tester.pumpAndSettle();
      expect(find.byType(DeleteAccountDialog), findsNothing);
      expect(remover.calls, 0);
    });

    testWidgets('Xác nhận thì xóa tài khoản và báo đã xóa', (tester) async {
      useIphoneSize(tester);
      final remover = FakeAccountRemover();
      await tester.pumpWidget(
        testApp(const Scaffold(body: AccountSheet()), accountRemover: remover),
      );
      await tester.pumpAndSettle();

      await openDialog(tester);
      await confirmDelete(tester);

      expect(remover.accountDeleted, isTrue);
      expect(find.text(AppStrings.deleteAccountDone), findsOneWidget);
    });

    testWidgets('Phải đăng nhập lại: hiện hướng dẫn', (tester) async {
      useIphoneSize(tester);
      final remover = FakeAccountRemover(
        failWith: const AuthFailure(AppStrings.deleteAccountNeedsRelogin),
      );
      await tester.pumpWidget(
        testApp(const Scaffold(body: AccountSheet()), accountRemover: remover),
      );
      await tester.pumpAndSettle();

      await openDialog(tester);
      await confirmDelete(tester);

      expect(remover.accountDeleted, isFalse);
      expect(find.text(AppStrings.deleteAccountNeedsRelogin), findsOneWidget);
    });
  });
}
