import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/common/app_config.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/services/premium_store.dart';
import 'package:flutter_2026/pages/bank_checkout_page.dart';
import 'package:flutter_2026/widgets/account_sheet.dart';
import 'package:flutter_2026/widgets/premium_section.dart';
import 'package:flutter_2026/widgets/privacy_policy_link.dart';

import 'fakes/fake_premium_store.dart';
import 'helpers/test_app.dart';

void main() {
  bankModeTests();

  testWidgets('Có ghi nguồn TMDB (bắt buộc theo điều khoản TMDB)', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const AccountSheet()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.tmdbCredit), findsOneWidget);
    expect(find.text(AppStrings.tmdbNotice), findsOneWidget);
  });

  testWidgets('Có link Chính sách bảo mật (Google Play yêu cầu)', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const AccountSheet()));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyPolicyLink), findsOneWidget);
    expect(find.text(AppStrings.privacyPolicy), findsOneWidget);
    expect(
      AppConfig.privacyPolicyUrl,
      startsWith(AppConfig.developerWebsite),
    );
  });

  testWidgets('Chưa mua: có nút Gỡ quảng cáo kèm giá, bấm thì mở thanh toán', (
    tester,
  ) async {
    final store = FakePremiumStore();
    await tester.pumpWidget(testApp(const AccountSheet(), premiumStore: store));
    await tester.pumpAndSettle();

    final buy = find.text(AppStrings.removeAdsFor('49.000 ₫'));
    expect(buy, findsOneWidget);
    expect(find.text(AppStrings.restorePurchases), findsOneWidget);

    await tester.tap(buy);
    await tester.pump();
    expect(store.buyCalls, 1);

    store.send(PurchaseOutcome.purchased);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.removeAdsDone), findsOneWidget);
    expect(buy, findsNothing);
  });

  testWidgets('Cửa hàng chưa mở bán: nút vẫn bấm được và báo lý do', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const AccountSheet(),
        premiumStore: FakePremiumStore(product: null),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.removeAds));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.storeUnavailable), findsOneWidget);
  });
}

void bankModeTests() {
  testWidgets('Bản chuyển khoản: nút mua mở trang VietQR, ẩn khôi phục', (
    tester,
  ) async {
    useIphoneSize(tester);
    final store = FakePremiumStore();
    await tester.pumpWidget(
      testApp(
        const Scaffold(body: PremiumSection(bankTransfer: true)),
        premiumStore: store,
      ),
    );
    await tester.pumpAndSettle();

    final buy = find.text(AppStrings.removeAdsFor(AppStrings.vnd(49000)));
    expect(buy, findsOneWidget);
    expect(find.text(AppStrings.restorePurchases), findsNothing);

    await tester.tap(buy);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BankCheckoutPage), findsOneWidget);
    expect(store.buyCalls, 0);
  });
}
