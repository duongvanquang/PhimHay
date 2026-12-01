import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/pages/bank_checkout_page.dart';
import 'package:flutter_2026/services/bank_order_service.dart';

import 'fakes/fake_bank_order_service.dart';
import 'fakes/fake_premium_repository.dart';
import 'helpers/test_app.dart';

/// Trang có vòng quay "đang chờ tiền về" chạy mãi nên không dùng pumpAndSettle.
Future<void> _showOrder(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('Hiện mã QR, số tiền, nội dung và tài khoản nhận; chép được', (
    tester,
  ) async {
    useIphoneSize(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );

    await tester.pumpWidget(
      testApp(
        const BankCheckoutPage(),
        bankOrderService: FakeBankOrderService(),
      ),
    );
    await _showOrder(tester);

    expect(find.byType(QrImageView), findsOneWidget);
    // Như Lumora: số tiền to dưới mã QR + dòng "Số tiền" trong danh sách.
    expect(find.text(AppStrings.vnd(49000)), findsNWidgets(2));
    expect(find.textContaining('Còn '), findsOneWidget);
    expect(find.text('PHMABCD2341'), findsOneWidget);
    expect(find.text('0123456789'), findsOneWidget);
    expect(find.text('NGUYEN VAN A'), findsOneWidget);
    expect(find.text(AppStrings.bankCheck), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.copyTransferContent));
    await tester.pump();
    expect(copied, 'PHMABCD2341');

    // Chép số tiền: chỉ chữ số, để dán vào app ngân hàng.
    await tester.tap(find.byTooltip(AppStrings.copyAmount));
    await tester.pump();
    expect(copied, '49000');
  });

  testWidgets('Mã hết hạn → nút tạo mã mới', (tester) async {
    useIphoneSize(tester);
    final service = FakeBankOrderService(
      expires: DateTime.now().subtract(const Duration(minutes: 1)),
    );
    await tester.pumpWidget(
      testApp(const BankCheckoutPage(), bankOrderService: service),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.bankExpired), findsOneWidget);
    // Như Lumora: vẫn giữ mã (tiền về trễ server vẫn nhận), có nút tạo mã mới,
    // và nhắc người đã chuyển đừng chuyển lại.
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(AppStrings.bankExpiredPaidHint), findsOneWidget);
    await tester.tap(find.text(AppStrings.bankNewCode));
    await tester.pumpAndSettle();
    expect(service.calls, 2);
  });

  testWidgets('Server lỗi → báo lỗi và nút thử lại', (tester) async {
    useIphoneSize(tester);
    await tester.pumpWidget(
      testApp(
        const BankCheckoutPage(),
        bankOrderService: FakeBankOrderService(
          failWith: BankOrderFailure.notConfigured,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.bankNotConfigured), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
  });

  testWidgets(
    'Tiền về (tài khoản được gỡ quảng cáo) → đóng trang, báo thành công',
    (tester) async {
      useIphoneSize(tester);
      final repo = FakePremiumRepository();
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => BankCheckoutPage.open(context),
                child: const Text('open'),
              ),
            ),
          ),
          bankOrderService: FakeBankOrderService(),
          premiumRepository: repo,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await _showOrder(tester);
      expect(find.byType(BankCheckoutPage), findsOneWidget);

      // Server (webhook SePay) ghi quyền cho tài khoản đang đăng nhập.
      await repo.claim(
        uid: testUserId,
        purchaseKey: 'bank_PHMABCD2341',
        productId: 'phimhay_remove_ads',
        platform: 'bank',
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(BankCheckoutPage), findsNothing);
      expect(find.text(AppStrings.purchaseSuccess), findsOneWidget);
    },
  );

  testWidgets('Bấm "Tôi đã chuyển khoản" → hỏi server, báo kết quả', (
    tester,
  ) async {
    useIphoneSize(tester);
    final service = FakeBankOrderService();
    await tester.pumpWidget(
      testApp(const BankCheckoutPage(), bankOrderService: service),
    );
    await _showOrder(tester);

    await tester.tap(find.text(AppStrings.bankCheck));
    await _showOrder(tester);
    expect(service.statusCalls, 1);
    expect(find.text(AppStrings.bankNotYet), findsOneWidget);
  });

  testWidgets('Đơn đã chuyển thiếu → hiện số tiền còn thiếu', (tester) async {
    useIphoneSize(tester);
    await tester.pumpWidget(
      testApp(
        const BankCheckoutPage(),
        bankOrderService: FakeBankOrderService(paidTotal: 48000),
      ),
    );
    await _showOrder(tester);
    expect(find.text(AppStrings.bankUnderpaid(48000, 1000)), findsOneWidget);
  });
}
