import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/blocs/bank_checkout/bank_checkout_cubit.dart';
import 'package:flutter_2026/blocs/bank_checkout/bank_checkout_state.dart';
import 'package:flutter_2026/common/app_config.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/services/bank_order_service.dart';

import '../fakes/fake_bank_order_service.dart';

void main() {
  checkTests();
  manualTests();

  late FakeBankOrderService service;

  setUp(() => service = FakeBankOrderService());

  blocTest<BankCheckoutCubit, BankCheckoutState>(
    'Mở trang: tạo đơn cho gói gỡ quảng cáo, hiện mã',
    build: () => BankCheckoutCubit(service),
    act: (cubit) => cubit.start(),
    expect: () => [
      const BankCheckoutState(status: BankCheckoutStatus.loading),
      isA<BankCheckoutState>()
          .having((s) => s.status, 'status', BankCheckoutStatus.ready)
          .having((s) => s.order?.code, 'code', 'PHMABCD2341'),
    ],
    verify: (_) => expect(service.lastProductId, AppConfig.removeAdsProductId),
  );

  final failures = {
    BankOrderFailure.alreadyPremium: AppStrings.removeAdsDone,
    BankOrderFailure.notConfigured: AppStrings.bankNotConfigured,
    BankOrderFailure.tooManyOrders: AppStrings.bankTooManyOrders,
    BankOrderFailure.notSignedIn: AppStrings.loginToBuy,
    BankOrderFailure.unknown: AppStrings.bankOrderFailed,
  };
  for (final entry in failures.entries) {
    blocTest<BankCheckoutCubit, BankCheckoutState>(
      'Server báo ${entry.key.name} → hiện "${entry.value}"',
      build: () => BankCheckoutCubit(FakeBankOrderService(failWith: entry.key)),
      act: (cubit) => cubit.start(),
      skip: 1,
      expect: () => [
        BankCheckoutState(
          status: BankCheckoutStatus.failed,
          message: entry.value,
        ),
      ],
    );
  }

  test('Đơn hết hạn khi qua giờ hết hạn', () async {
    final cubit = BankCheckoutCubit(
      FakeBankOrderService(expires: DateTime(2026, 11, 30, 18)),
    );
    await cubit.start();
    expect(cubit.state.isExpired(DateTime(2026, 11, 30, 17, 59)), isFalse);
    expect(cubit.state.isExpired(DateTime(2026, 11, 30, 18)), isTrue);
    await cubit.close();
  });

  test('Tạo mã mới → gọi server lại', () async {
    final cubit = BankCheckoutCubit(service);
    await cubit.start();
    await cubit.start();
    expect(service.calls, 2);
    expect(cubit.state.order?.code, 'PHMABCD2342');
    await cubit.close();
  });
}

void checkTests() {
  group('Nút "Tôi đã chuyển khoản"', () {
    Future<BankCheckoutCubit> ready(FakeBankOrderService service) async {
      final cubit = BankCheckoutCubit(service);
      await cubit.start();
      return cubit;
    }

    test('Chưa nhận được tiền → báo chờ thêm', () async {
      final cubit = await ready(FakeBankOrderService());
      await cubit.check();
      expect(cubit.state.notice, AppStrings.bankNotYet);
      expect(cubit.state.checking, isFalse);
      await cubit.close();
    });

    test('Chuyển thiếu → báo đã nhận bao nhiêu, còn thiếu bao nhiêu', () async {
      final service = FakeBankOrderService();
      final cubit = await ready(service);
      service
        ..serverStatus = 'underpaid'
        ..paidTotal = 48000;
      await cubit.check();
      expect(cubit.state.notice, AppStrings.bankUnderpaid(48000, 1000));
      expect(cubit.state.paidTotal, 48000);
      await cubit.close();
    });

    test(
      'Đã nhận đủ → báo đã nhận (trang tự đóng khi tài khoản được gỡ)',
      () async {
        final service = FakeBankOrderService();
        final cubit = await ready(service);
        service.serverStatus = 'paid';
        await cubit.check();
        expect(cubit.state.notice, AppStrings.bankReceived);
        await cubit.close();
      },
    );

    test('Tài khoản đã gỡ từ trước → báo sẽ hoàn tiền', () async {
      final service = FakeBankOrderService();
      final cubit = await ready(service);
      service.serverStatus = 'refund';
      await cubit.check();
      expect(cubit.state.notice, AppStrings.bankRefund);
      await cubit.close();
    });

    test('Không hỏi được server → báo kiểm tra mạng', () async {
      final cubit = await ready(FakeBankOrderService(statusFails: true));
      await cubit.check();
      expect(cubit.state.notice, AppStrings.bankCheckFailed);
      expect(cubit.state.checking, isFalse);
      await cubit.close();
    });

    test('Mở lại đơn đã chuyển thiếu → nhớ số tiền đã nhận', () async {
      final cubit = await ready(FakeBankOrderService(paidTotal: 48000));
      expect(cubit.state.paidTotal, 48000);
      await cubit.close();
    });
  });
}

void manualTests() {
  group('Chế độ duyệt tay', () {
    test('Đơn chưa được duyệt → báo chờ chủ app duyệt', () async {
      final cubit = BankCheckoutCubit(FakeBankOrderService(isManual: true));
      await cubit.start();
      await cubit.check();
      expect(cubit.state.notice, AppStrings.bankNotApproved);
      await cubit.close();
    });

    test('Đơn bị từ chối → báo liên hệ hỗ trợ', () async {
      final service = FakeBankOrderService(isManual: true);
      final cubit = BankCheckoutCubit(service);
      await cubit.start();
      service.serverStatus = 'rejected';
      await cubit.check();
      expect(cubit.state.notice, AppStrings.bankRejected);
      await cubit.close();
    });

    test('Cubit cho trang biết đang duyệt tay (để hiện đúng ghi chú)', () {
      expect(
        BankCheckoutCubit(FakeBankOrderService(isManual: true)).isManual,
        isTrue,
      );
      expect(BankCheckoutCubit(FakeBankOrderService()).isManual, isFalse);
    });
  });
}
