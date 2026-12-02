import 'package:cloud_firestore/cloud_firestore.dart';

import '../common/app_store_products.dart';
import '../common/app_limits.dart';
import '../common/app_bank_status.dart';
import '../common/app_firestore.dart';
import '../models/admin_order.dart';

/// Đơn đã được duyệt / từ chối trước đó (vd: admin khác vừa bấm).
class OrderHandled implements Exception {
  const OrderHandled();
}

/// Người mua đã gỡ quảng cáo từ trước: không duyệt, hãy từ chối và hoàn tiền.
class BuyerAlreadyPremium implements Exception {
  const BuyerAlreadyPremium();
}

/// Trang Quản trị: duyệt tay đơn chuyển khoản. Test dùng bản giả.
abstract interface class AdminRepository {
  /// Có tài liệu admins/{uid} (tạo tay trên Firebase Console).
  Future<bool> isAdmin(String uid);

  /// Đơn đang chờ duyệt, cập nhật trực tiếp.
  Stream<List<AdminOrder>> watchPending();

  /// Duyệt: đơn → paid và gỡ quảng cáo cho người mua, trong một giao dịch.
  /// Ném [OrderHandled] hoặc [BuyerAlreadyPremium].
  Future<void> approve(AdminOrder order, String adminUid);

  /// Từ chối (tiền không về / sai số tiền). Ném [OrderHandled].
  Future<void> reject(AdminOrder order, String adminUid);
}

/// Bản thật trên Firestore. Quy tắc bảo mật: firestore.rules (bankOrders, admins).
class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({this._firestore});

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  Future<bool> isAdmin(String uid) async {
    try {
      return (await _db.doc(AppFirestore.adminDoc(uid)).get()).exists;
    } on FirebaseException {
      return false;
    }
  }

  @override
  Stream<List<AdminOrder>> watchPending() => _db
      .collection(AppFirestore.bankOrders)
      .where(AppFirestore.status, isEqualTo: AppBankStatus.pending)
      .limit(AppLimits.adminOrdersMax)
      .snapshots()
      .map(
        (snap) => [
          for (final doc in snap.docs)
            AdminOrder(
              code: doc.id,
              uid: doc.data()[AppFirestore.uid].toString(),
              email: doc.data()[AppFirestore.email].toString(),
              productId: doc.data()[AppFirestore.productId].toString(),
              amount: (doc.data()[AppFirestore.amount] as num).toInt(),
              createdAt:
                  (doc.data()[AppFirestore.createdAt] as Timestamp?)
                      ?.toDate() ??
                  DateTime.now(),
            ),
        ],
      );

  @override
  Future<void> approve(AdminOrder order, String adminUid) => _db.runTransaction(
    (tx) async {
      final orderRef = _db.doc(AppFirestore.bankOrderDoc(order.code));
      final premiumRef = _db.doc(AppFirestore.premiumDoc(order.uid));
      final snap = await tx.get(orderRef);
      if (snap.data()?[AppFirestore.status] != AppBankStatus.pending) {
        throw const OrderHandled();
      }
      if ((await tx.get(premiumRef)).exists) throw const BuyerAlreadyPremium();
      final purchaseKey = AppStoreProducts.purchaseKey(
        AppStoreProducts.bank,
        order.code,
      );
      final productId = snap.data()?[AppFirestore.productId].toString();
      tx
        ..update(orderRef, _handled(AppBankStatus.paid, adminUid))
        ..set(_db.doc(AppFirestore.purchaseDoc(purchaseKey)), {
          AppFirestore.uid: order.uid,
          AppFirestore.productId: productId,
          AppFirestore.platform: AppStoreProducts.bank,
          AppFirestore.createdAt: FieldValue.serverTimestamp(),
        })
        ..set(premiumRef, {
          AppFirestore.purchaseKey: purchaseKey,
          AppFirestore.productId: productId,
          AppFirestore.platform: AppStoreProducts.bank,
          AppFirestore.grantedAt: FieldValue.serverTimestamp(),
        });
    },
  );

  @override
  Future<void> reject(AdminOrder order, String adminUid) =>
      _db.runTransaction((tx) async {
        final orderRef = _db.doc(AppFirestore.bankOrderDoc(order.code));
        final snap = await tx.get(orderRef);
        if (snap.data()?[AppFirestore.status] != AppBankStatus.pending) {
          throw const OrderHandled();
        }
        tx.update(orderRef, _handled(AppBankStatus.rejected, adminUid));
      });

  static Map<String, Object> _handled(String status, String adminUid) => {
    AppFirestore.status: status,
    AppFirestore.handledBy: adminUid,
    AppFirestore.handledAt: FieldValue.serverTimestamp(),
  };
}
