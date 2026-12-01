import 'dart:async';

import 'package:flutter_2026/services/premium_repository.dart';

/// Firestore giả trong bộ nhớ, cùng luật "1 giao dịch ↔ 1 tài khoản".
class FakePremiumRepository implements PremiumRepository {
  /// purchaseKey → uid
  final Map<String, String> purchases = {};
  final Set<String> premiumUids = {};

  /// true = lần ghi tới bị lỗi (giả lập mất mạng).
  bool failNextClaim = false;

  /// Lần ghi tới ném lỗi lạ (không phải lỗi Firebase).
  Object? throwNextClaim;

  final _changes = StreamController<void>.broadcast();

  /// Ghi sẵn: [uid] đã gỡ quảng cáo bằng giao dịch [purchaseKey].
  void seed(String uid, {String purchaseKey = 'ios_1'}) {
    purchases[purchaseKey] = uid;
    premiumUids.add(uid);
  }

  @override
  Stream<bool> watch(String uid) {
    StreamSubscription<void>? changes;
    late final StreamController<bool> controller;
    controller = StreamController<bool>(
      onListen: () {
        controller.add(premiumUids.contains(uid));
        changes = _changes.stream.listen(
          (_) => controller.add(premiumUids.contains(uid)),
        );
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<ClaimResult> claim({
    required String uid,
    required String purchaseKey,
    required String productId,
    required String platform,
  }) async {
    final unexpected = throwNextClaim;
    if (unexpected != null) {
      throwNextClaim = null;
      throw unexpected;
    }
    if (failNextClaim) {
      failNextClaim = false;
      throw const PremiumSaveException('offline');
    }
    final owner = purchases[purchaseKey];
    if (owner != null && owner != uid) return ClaimResult.ownedByOther;
    purchases[purchaseKey] = uid;
    premiumUids.add(uid);
    _changes.add(null);
    return ClaimResult.granted;
  }
}
