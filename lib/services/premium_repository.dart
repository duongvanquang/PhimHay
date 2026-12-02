import 'package:cloud_firestore/cloud_firestore.dart';

import '../common/app_logs.dart';
import '../common/app_firestore.dart';

/// Kết quả gắn một giao dịch vào tài khoản.
enum ClaimResult {
  /// Tài khoản này đã có quyền gỡ quảng cáo.
  granted,

  /// Giao dịch đã thuộc tài khoản khác (vd: dùng chung Apple ID trên 1 máy).
  ownedByOther,
}

/// Không ghi được lên máy chủ (mất mạng, bị chặn quyền...).
class PremiumSaveException implements Exception {
  const PremiumSaveException(this.cause);

  final Object cause;

  @override
  String toString() => AppLogs.premiumSaveException(cause);
}

/// Nơi lưu "tài khoản nào đã gỡ quảng cáo". Test dùng bản giả.
abstract interface class PremiumRepository {
  /// true khi tài khoản [uid] đã gỡ quảng cáo. Phát lại mỗi khi thay đổi.
  Stream<bool> watch(String uid);

  /// Gắn giao dịch [purchaseKey] vào tài khoản [uid].
  /// Ném [PremiumSaveException] khi không ghi được.
  Future<ClaimResult> claim({
    required String uid,
    required String purchaseKey,
    required String productId,
    required String platform,
  });
}

/// Bản thật trên Cloud Firestore:
/// - `premium/{uid}`: tài khoản đã gỡ quảng cáo.
/// - `purchases/{purchaseKey}`: giao dịch thuộc tài khoản nào (1 giao dịch ↔ 1 tài khoản).
/// Quy tắc bảo mật: firestore.rules.
class FirestorePremiumRepository implements PremiumRepository {
  FirestorePremiumRepository({this._firestore});

  final FirebaseFirestore? _firestore;

  /// Lấy khi cần: app chưa kết nối Firebase thì không ai đăng nhập,
  /// nên không bao giờ chạm tới Firestore.
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _premium(String uid) =>
      _db.collection(AppFirestore.premium).doc(uid);

  DocumentReference<Map<String, dynamic>> _purchase(String key) =>
      _db.collection(AppFirestore.purchases).doc(key);

  @override
  Stream<bool> watch(String uid) =>
      _premium(uid).snapshots().map((doc) => doc.exists);

  @override
  Future<ClaimResult> claim({
    required String uid,
    required String purchaseKey,
    required String productId,
    required String platform,
  }) async {
    try {
      return await _db.runTransaction((tx) async {
        final purchaseRef = _purchase(purchaseKey);
        final premiumRef = _premium(uid);
        final purchase = await tx.get(purchaseRef);
        final premium = await tx.get(premiumRef);

        final owner = purchase.data()?[AppFirestore.uid];
        if (purchase.exists && owner != uid) return ClaimResult.ownedByOther;

        if (!purchase.exists) {
          tx.set(purchaseRef, {
            AppFirestore.uid: uid,
            AppFirestore.productId: productId,
            AppFirestore.platform: platform,
            AppFirestore.createdAt: FieldValue.serverTimestamp(),
          });
        }
        if (!premium.exists) {
          tx.set(premiumRef, {
            AppFirestore.purchaseKey: purchaseKey,
            AppFirestore.productId: productId,
            AppFirestore.platform: platform,
            AppFirestore.grantedAt: FieldValue.serverTimestamp(),
          });
        }
        return ClaimResult.granted;
      });
    } on FirebaseException catch (e) {
      throw PremiumSaveException(e);
    }
  }
}
