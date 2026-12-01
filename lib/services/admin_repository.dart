import 'package:cloud_firestore/cloud_firestore.dart';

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

  static const int _maxOrders = 100;

  @override
  Future<bool> isAdmin(String uid) async {
    try {
      return (await _db.doc('admins/$uid').get()).exists;
    } on FirebaseException {
      return false;
    }
  }

  @override
  Stream<List<AdminOrder>> watchPending() => _db
      .collection('bankOrders')
      .where('status', isEqualTo: 'pending')
      .limit(_maxOrders)
      .snapshots()
      .map(
        (snap) => [
          for (final doc in snap.docs)
            AdminOrder(
              code: doc.id,
              uid: '${doc.data()['uid']}',
              email: '${doc.data()['email']}',
              productId: '${doc.data()['productId']}',
              amount: (doc.data()['amount'] as num).toInt(),
              createdAt:
                  (doc.data()['createdAt'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
            ),
        ],
      );

  @override
  Future<void> approve(AdminOrder order, String adminUid) => _db.runTransaction(
    (tx) async {
      final orderRef = _db.doc('bankOrders/${order.code}');
      final premiumRef = _db.doc('premium/${order.uid}');
      final snap = await tx.get(orderRef);
      if (snap.data()?['status'] != 'pending') throw const OrderHandled();
      if ((await tx.get(premiumRef)).exists) throw const BuyerAlreadyPremium();
      final purchaseKey = 'bank_${order.code}';
      final productId = '${snap.data()?['productId']}';
      tx
        ..update(orderRef, _handled('paid', adminUid))
        ..set(_db.doc('purchases/$purchaseKey'), {
          'uid': order.uid,
          'productId': productId,
          'platform': 'bank',
          'createdAt': FieldValue.serverTimestamp(),
        })
        ..set(premiumRef, {
          'purchaseKey': purchaseKey,
          'productId': productId,
          'platform': 'bank',
          'grantedAt': FieldValue.serverTimestamp(),
        });
    },
  );

  @override
  Future<void> reject(AdminOrder order, String adminUid) =>
      _db.runTransaction((tx) async {
        final orderRef = _db.doc('bankOrders/${order.code}');
        final snap = await tx.get(orderRef);
        if (snap.data()?['status'] != 'pending') throw const OrderHandled();
        tx.update(orderRef, _handled('rejected', adminUid));
      });

  static Map<String, Object> _handled(String status, String adminUid) => {
    'status': status,
    'handledBy': adminUid,
    'handledAt': FieldValue.serverTimestamp(),
  };
}
