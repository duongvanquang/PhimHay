import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import '../common/app_config.dart';
import '../common/app_logs.dart';
import '../common/app_store_products.dart';

/// Kết quả cửa hàng gửi về sau khi mua / khôi phục.
enum PurchaseOutcome { purchased, pending, canceled, failed }

/// Một lần cửa hàng báo về. Khi [outcome] là `purchased` thì có [purchaseKey]:
/// mã giao dịch không đổi khi khôi phục, dùng để gắn giao dịch với 1 tài khoản.
class PurchaseEvent {
  const PurchaseEvent(
    this.outcome, {
    this.purchaseKey,
    this.productId,
    this.platform,
    this.complete,
  });

  final PurchaseOutcome outcome;
  final String? purchaseKey;
  final String? productId;

  /// 'ios', 'android' hoặc 'macos'.
  final String? platform;

  /// Báo cửa hàng "đã giao hàng". Chỉ gọi SAU KHI đã lưu quyền lên máy chủ:
  /// chưa gọi thì iOS gửi lại giao dịch ở lần mở app sau (Google Play tự hoàn
  /// tiền nếu quá 3 ngày chưa báo). null = không cần báo.
  final Future<void> Function()? complete;
}

/// Sản phẩm "Gỡ quảng cáo" đọc từ cửa hàng. [price] đã có đơn vị tiền ("49.000 ₫").
class StoreProduct {
  const StoreProduct({required this.id, required this.price});

  final String id;
  final String price;
}

/// Cửa hàng bán gói "Gỡ quảng cáo" (mua 1 lần). Test dùng bản giả.
abstract interface class PremiumStore {
  /// Kết quả mua / khôi phục, kể cả giao dịch dở dang từ lần mở app trước.
  Stream<PurchaseEvent> get events;

  /// null = cửa hàng không dùng được hoặc chưa tạo sản phẩm.
  Future<StoreProduct?> loadProduct();

  /// Mở bảng thanh toán của cửa hàng. false = không mở được.
  Future<bool> buy();

  /// Hỏi cửa hàng các giao dịch đã mua (cài lại app, đổi máy).
  Future<void> restore();

  Future<void> dispose();
}

/// Bản thật: App Store (iOS, macOS) và Google Play (Android).
/// Sản phẩm phải được tạo trên App Store Connect / Google Play Console với mã
/// [AppConfig.removeAdsProductId], loại "Non-consumable" / "One-time product".
class InAppPurchaseStore implements PremiumStore {
  InAppPurchaseStore({this.productId = AppConfig.removeAdsProductId});

  final String productId;

  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  final _events = StreamController<PurchaseEvent>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _purchases;
  ProductDetails? _product;

  InAppPurchase get _store => InAppPurchase.instance;

  static String get _platform => Platform.isAndroid
      ? AppStoreProducts.android
      : Platform.isIOS
      ? AppStoreProducts.ios
      : AppStoreProducts.macos;

  /// Phải nghe sớm (lúc mở app) để không lỡ giao dịch cửa hàng gửi lại.
  void _listen() {
    if (!isSupported || _purchases != null) return;
    _purchases = _store.purchaseStream.listen(
      _onPurchases,
      onError: (Object _) =>
          _events.add(const PurchaseEvent(PurchaseOutcome.failed)),
    );
  }

  /// Mã giao dịch không đổi giữa lần mua và các lần khôi phục, dùng làm mã
  /// tài liệu Firestore. iOS: mã giao dịch gốc; Android: purchaseToken.
  /// null khi cửa hàng không đưa mã nào (KHÔNG BAO GIỜ trả "ios_null").
  @visibleForTesting
  static String? purchaseKeyOf(PurchaseDetails purchase) {
    final String prefix;
    final String? id;
    if (purchase is SK2PurchaseDetails) {
      prefix = AppStoreProducts.ios;
      id =
          purchase.sk2Transaction?.originalId ??
          _originalIdFromJson(
            purchase.verificationData.localVerificationData,
          ) ??
          purchase.purchaseID;
    } else if (purchase is AppStorePurchaseDetails) {
      prefix = AppStoreProducts.ios;
      final original = purchase.skPaymentTransaction.originalTransaction;
      id = original?.transactionIdentifier ?? purchase.purchaseID;
    } else {
      prefix = AppStoreProducts.android;
      id = purchase.verificationData.serverVerificationData;
    }
    if (id == null || id.isEmpty) return null;
    return AppStoreProducts.purchaseKey(prefix, id);
  }

  /// Thư viện StoreKit 2 bỏ mã giao dịch khi mã bằng 0 (giao dịch đầu tiên khi
  /// thử bằng Xcode), nhưng JSON của giao dịch vẫn có "originalTransactionId".
  static String? _originalIdFromJson(String json) {
    if (json.isEmpty) return null;
    try {
      final data = jsonDecode(json);
      final id = data is Map
          ? data[AppStoreProducts.originalTransactionIdKey]
          : null;
      return id?.toString();
    } on FormatException {
      return null;
    }
  }

  /// Kết quả thật của giao dịch. Google Play khi khôi phục luôn báo "restored",
  /// kể cả giao dịch người dùng CHƯA trả tiền xong → phải xem purchaseState.
  @visibleForTesting
  static PurchaseOutcome outcomeOf(PurchaseDetails purchase) {
    final outcome = switch (purchase.status) {
      PurchaseStatus.purchased ||
      PurchaseStatus.restored => PurchaseOutcome.purchased,
      PurchaseStatus.pending => PurchaseOutcome.pending,
      PurchaseStatus.canceled => PurchaseOutcome.canceled,
      PurchaseStatus.error => PurchaseOutcome.failed,
    };
    if (outcome == PurchaseOutcome.purchased &&
        purchase is GooglePlayPurchaseDetails &&
        purchase.billingClientPurchase.purchaseState !=
            PurchaseStateWrapper.purchased) {
      return PurchaseOutcome.pending;
    }
    return outcome;
  }

  /// Báo cửa hàng đã giao hàng. Lỗi ở đây không được chặn các giao dịch khác.
  /// Bắt cả Error: thư viện StoreKit 2 ném lỗi null-check với giao dịch số 0
  /// (giao dịch đầu tiên khi thử bằng Xcode).
  Future<void> _complete(PurchaseDetails purchase) async {
    try {
      await _store.completePurchase(purchase);
    } catch (e) {
      debugPrint(AppLogs.completePurchaseFailed(e));
    }
  }

  void _onPurchases(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      if (purchase.productID != productId) continue;
      final outcome = outcomeOf(purchase);
      final needsComplete = purchase.pendingCompletePurchase;
      switch (outcome) {
        case PurchaseOutcome.purchased:
          // Báo "đã giao hàng" sau, khi PremiumCubit đã lưu quyền lên máy chủ.
          _events.add(
            PurchaseEvent(
              outcome,
              purchaseKey: purchaseKeyOf(purchase),
              productId: purchase.productID,
              platform: _platform,
              complete: needsComplete ? () => _complete(purchase) : null,
            ),
          );
        case PurchaseOutcome.pending:
          // Chưa trả tiền xong: không được báo "đã giao hàng".
          _events.add(PurchaseEvent(outcome));
        case PurchaseOutcome.canceled || PurchaseOutcome.failed:
          _events.add(PurchaseEvent(outcome));
          if (needsComplete) unawaited(_complete(purchase));
      }
    }
  }

  @override
  Stream<PurchaseEvent> get events {
    _listen();
    return _events.stream;
  }

  @override
  Future<StoreProduct?> loadProduct() async {
    _listen();
    if (!isSupported) return null;
    try {
      if (!await _store.isAvailable()) return null;
      final response = await _store.queryProductDetails({productId});
      if (response.productDetails.isEmpty) return null;
      final product = _product = response.productDetails.first;
      return StoreProduct(id: product.id, price: product.price);
    } on Exception {
      return null;
    }
  }

  @override
  Future<bool> buy() async {
    final product = _product;
    if (product == null) return false;
    try {
      return await _store.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> restore() async {
    _listen();
    if (!isSupported) return;
    try {
      await _store.restorePurchases();
    } on Exception {
      _events.add(const PurchaseEvent(PurchaseOutcome.failed));
    }
  }

  @override
  Future<void> dispose() async {
    await _purchases?.cancel();
    await _events.close();
  }
}
