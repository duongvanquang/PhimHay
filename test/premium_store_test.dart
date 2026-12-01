import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

import 'package:flutter_2026/services/premium_store.dart';

PurchaseVerificationData _verification({
  String local = '',
  String server = '',
}) => PurchaseVerificationData(
  localVerificationData: local,
  serverVerificationData: server,
  source: 'test',
);

SK2PurchaseDetails _sk2({
  String? purchaseID,
  SK2Transaction? transaction,
  String json = '',
}) => SK2PurchaseDetails(
  productID: 'phimhay_remove_ads',
  purchaseID: purchaseID,
  verificationData: _verification(local: json),
  transactionDate: null,
  status: PurchaseStatus.restored,
  sk2Transaction: transaction,
);

GooglePlayPurchaseDetails _play(
  PurchaseStatus status,
  PurchaseStateWrapper state,
) => GooglePlayPurchaseDetails(
  purchaseID: 'GPA.1',
  productID: 'phimhay_remove_ads',
  verificationData: _verification(server: 'token'),
  transactionDate: '0',
  status: status,
  billingClientPurchase: PurchaseWrapper(
    orderId: 'GPA.1',
    packageName: 'com.duongvanquang.phimhay',
    purchaseTime: 0,
    purchaseToken: 'token',
    signature: '',
    products: const ['phimhay_remove_ads'],
    isAutoRenewing: false,
    originalJson: '{}',
    isAcknowledged: false,
    purchaseState: state,
  ),
);

void main() {
  group('Kết quả giao dịch', () {
    test('Android: khôi phục giao dịch CHƯA trả tiền xong → đang chờ, không gỡ quảng cáo', () {
      final purchase = _play(
        PurchaseStatus.restored,
        PurchaseStateWrapper.pending,
      );
      expect(InAppPurchaseStore.outcomeOf(purchase), PurchaseOutcome.pending);
    });

    test('Android: khôi phục giao dịch đã trả tiền → đã mua', () {
      final purchase = _play(
        PurchaseStatus.restored,
        PurchaseStateWrapper.purchased,
      );
      expect(InAppPurchaseStore.outcomeOf(purchase), PurchaseOutcome.purchased);
    });

    test('iOS: khôi phục → đã mua; hủy → hủy', () {
      expect(InAppPurchaseStore.outcomeOf(_sk2()), PurchaseOutcome.purchased);
      final canceled = SK2PurchaseDetails(
        productID: 'phimhay_remove_ads',
        purchaseID: null,
        verificationData: _verification(),
        transactionDate: null,
        status: PurchaseStatus.canceled,
      );
      expect(InAppPurchaseStore.outcomeOf(canceled), PurchaseOutcome.canceled);
    });
  });

  group('Mã giao dịch (purchaseKey)', () {
    test('iOS: dùng mã giao dịch GỐC (khôi phục vẫn ra cùng mã)', () {
      final purchase = _sk2(
        purchaseID: '2000000999',
        transaction: SK2Transaction(
          id: '2000000999',
          originalId: '2000000123',
          productId: 'phimhay_remove_ads',
          purchaseDate: '0',
          appAccountToken: null,
        ),
      );
      expect(InAppPurchaseStore.purchaseKeyOf(purchase), 'ios_2000000123');
    });

    test('iOS: thư viện không đưa mã (giao dịch số 0 khi thử bằng Xcode) → đọc từ JSON giao dịch', () {
      final purchase = _sk2(
        json: '{"transactionId":"0","originalTransactionId":"0","productId":"phimhay_remove_ads"}',
      );
      expect(InAppPurchaseStore.purchaseKeyOf(purchase), 'ios_0');
    });

    test('iOS: không có mã nào → null, không bao giờ ra "ios_null"', () {
      expect(InAppPurchaseStore.purchaseKeyOf(_sk2()), isNull);
      expect(InAppPurchaseStore.purchaseKeyOf(_sk2(json: 'not json')), isNull);
    });

    test(
      'Android: dùng purchaseToken, bỏ ký tự "/" để làm mã tài liệu Firestore',
      () {
        final purchase = PurchaseDetails(
          productID: 'phimhay_remove_ads',
          purchaseID: 'GPA.1234',
          verificationData: _verification(server: 'abc/def.ghi'),
          transactionDate: null,
          status: PurchaseStatus.purchased,
        );
        expect(
          InAppPurchaseStore.purchaseKeyOf(purchase),
          'android_abc_def.ghi',
        );
      },
    );

    test('Android: thiếu purchaseToken → null', () {
      final purchase = PurchaseDetails(
        productID: 'phimhay_remove_ads',
        purchaseID: null,
        verificationData: _verification(),
        transactionDate: null,
        status: PurchaseStatus.purchased,
      );
      expect(InAppPurchaseStore.purchaseKeyOf(purchase), isNull);
    });
  });
}
