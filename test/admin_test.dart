import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/blocs/admin/admin_orders_cubit.dart';
import 'package:flutter_2026/blocs/admin/admin_orders_state.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/admin_order.dart';
import 'package:flutter_2026/pages/admin_page.dart';
import 'package:flutter_2026/services/admin_repository.dart';
import 'package:flutter_2026/widgets/account_sheet.dart';

import 'fakes/fake_admin_repository.dart';
import 'helpers/test_app.dart';

final _orderA = AdminOrder(
  code: 'PHMAAAA2222',
  uid: 'buyer-a',
  email: 'a@thu.vn',
  amount: 49000,
  createdAt: DateTime(2026, 11, 30, 18, 5),
);
final _orderB = AdminOrder(
  code: 'PHMBBBB3333',
  uid: 'buyer-b',
  email: 'b@thu.vn',
  amount: 49000,
  createdAt: DateTime(2026, 11, 30, 18, 9),
);

void main() {
  group('AdminOrdersCubit', () {
    blocTest<AdminOrdersCubit, AdminOrdersState>(
      'Hiện đơn chờ duyệt, mới nhất trước',
      build: () => AdminOrdersCubit(
        FakeAdminRepository(orders: [_orderA, _orderB]),
        'admin',
      ),
      wait: const Duration(milliseconds: 10),
      verify: (cubit) {
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.visible.map((o) => o.code), [
          'PHMBBBB3333',
          'PHMAAAA2222',
        ]);
      },
    );

    test('Tìm theo mã (không phân biệt hoa thường) hoặc email', () async {
      final cubit = AdminOrdersCubit(
        FakeAdminRepository(orders: [_orderA, _orderB]),
        'admin',
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      cubit.search('bbbb');
      expect(cubit.state.visible.single.code, 'PHMBBBB3333');
      cubit.search('a@thu');
      expect(cubit.state.visible.single.code, 'PHMAAAA2222');
      await cubit.close();
    });

    test('Duyệt → đơn biến khỏi danh sách, báo đã duyệt', () async {
      final repo = FakeAdminRepository(orders: [_orderA]);
      final cubit = AdminOrdersCubit(repo, 'admin');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await cubit.approve(_orderA);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(repo.approved, ['PHMAAAA2222']);
      expect(cubit.state.message, AppStrings.adminApproved('PHMAAAA2222'));
      expect(cubit.state.visible, isEmpty);
      await cubit.close();
    });

    test('Từ chối → báo đã từ chối', () async {
      final repo = FakeAdminRepository(orders: [_orderA]);
      final cubit = AdminOrdersCubit(repo, 'admin');
      await cubit.reject(_orderA);
      expect(repo.rejected, ['PHMAAAA2222']);
      expect(cubit.state.message, AppStrings.adminRejected('PHMAAAA2222'));
      await cubit.close();
    });

    final failures = {
      const OrderHandled(): AppStrings.adminHandled,
      const BuyerAlreadyPremium(): AppStrings.adminBuyerPremium,
      StateError('mất mạng'): AppStrings.adminFailed,
    };
    for (final entry in failures.entries) {
      test('Duyệt lỗi ${entry.key.runtimeType} → "${entry.value}"', () async {
        final repo = FakeAdminRepository(orders: [_orderA])
          ..failNext = entry.key;
        final cubit = AdminOrdersCubit(repo, 'admin');
        await cubit.approve(_orderA);
        expect(cubit.state.message, entry.value);
        expect(cubit.state.busyCode, isNull);
        await cubit.close();
      });
    }
  });

  group('Trang Quản trị', () {
    testWidgets('Duyệt phải xác nhận số tiền và nội dung trước', (
      tester,
    ) async {
      useIphoneSize(tester);
      final repo = FakeAdminRepository(orders: [_orderA]);
      await tester.pumpWidget(
        testApp(const AdminPage(), adminRepository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.text('PHMAAAA2222'), findsOneWidget);
      expect(find.text('a@thu.vn'), findsOneWidget);

      await tester.tap(find.text(AppStrings.adminApprove));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.adminConfirmApprove('PHMAAAA2222', 49000)),
        findsOneWidget,
      );
      expect(repo.approved, isEmpty);

      await tester.tap(find.text(AppStrings.adminApprove).last);
      await tester.pumpAndSettle();
      expect(repo.approved, ['PHMAAAA2222']);
      expect(find.text('PHMAAAA2222'), findsNothing);
    });

    testWidgets('Không có đơn chờ → báo trống', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(
        testApp(const AdminPage(), adminRepository: FakeAdminRepository()),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.adminEmpty), findsOneWidget);
    });
  });

  group('Nút Quản trị trong bảng tài khoản', () {
    testWidgets('Admin thấy nút Quản trị', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(
        testApp(
          const Scaffold(body: AccountSheet()),
          adminRepository: FakeAdminRepository(admins: {testUserId}),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.admin), findsOneWidget);
    });

    testWidgets('Người thường không thấy', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(
        testApp(
          const Scaffold(body: AccountSheet()),
          adminRepository: FakeAdminRepository(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.admin), findsNothing);
    });
  });
}
