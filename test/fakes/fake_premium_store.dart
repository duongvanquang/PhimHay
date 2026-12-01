import 'dart:async';

import 'package:flutter_2026/services/premium_store.dart';

/// Cửa hàng giả: test tự chọn sản phẩm, kết quả mua và kết quả khôi phục.
class FakePremiumStore implements PremiumStore {
  FakePremiumStore({
    this.product = const StoreProduct(id: 'remove_ads', price: '49.000 ₫'),
    this.failedLoads = 0,
    this.buyStarts = true,
    this.restoreOutcome,
    this.restoreKey = 'ios_1',
  });

  final StoreProduct? product;

  /// Số lần đầu lấy sản phẩm bị lỗi (giả lập mất mạng lúc mở app).
  int failedLoads;

  /// false = bảng thanh toán không mở được.
  final bool buyStarts;

  /// Khôi phục thì cửa hàng gửi kết quả này (null = không có giao dịch cũ).
  final PurchaseOutcome? restoreOutcome;

  /// Mã giao dịch gửi kèm khi khôi phục.
  final String restoreKey;

  final _events = StreamController<PurchaseEvent>.broadcast();
  int buyCalls = 0;

  /// Mã các giao dịch app đã báo cửa hàng "đã giao hàng" (completePurchase).
  final List<String?> completed = [];

  /// true = báo "đã giao hàng" bị thư viện cửa hàng ném lỗi.
  bool completeThrows = false;

  Future<void> _complete(String? key) async {
    if (completeThrows) throw TypeError();
    completed.add(key);
  }

  /// Giả lập cửa hàng gửi kết quả về app.
  void send(PurchaseOutcome outcome, {String purchaseKey = 'ios_1'}) {
    final purchased = outcome == PurchaseOutcome.purchased;
    _events.add(
      PurchaseEvent(
        outcome,
        purchaseKey: purchased ? purchaseKey : null,
        productId: purchased ? 'remove_ads' : null,
        platform: purchased ? 'ios' : null,
        complete: purchased ? () => _complete(purchaseKey) : null,
      ),
    );
  }

  /// Giả lập cửa hàng báo về nhưng không đọc được mã giao dịch.
  void sendWithoutKey(PurchaseOutcome outcome) => _events.add(
    PurchaseEvent(
      outcome,
      productId: 'remove_ads',
      platform: 'ios',
      complete: () => _complete(null),
    ),
  );

  @override
  Stream<PurchaseEvent> get events => _events.stream;

  @override
  Future<StoreProduct?> loadProduct() async {
    if (failedLoads > 0) {
      failedLoads--;
      return null;
    }
    return product;
  }

  @override
  Future<bool> buy() async {
    buyCalls++;
    return buyStarts;
  }

  @override
  Future<void> restore() async {
    final outcome = restoreOutcome;
    if (outcome != null) send(outcome, purchaseKey: restoreKey);
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Future<void> dispose() => _events.close();
}
