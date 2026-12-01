import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../common/app_config.dart';
import '../models/bank_order.dart';

/// Vì sao không tạo được đơn chuyển khoản.
enum BankOrderFailure {
  alreadyPremium,
  notConfigured,
  tooManyOrders,
  notSignedIn,
  unknown,
}

class BankOrderException implements Exception {
  const BankOrderException(this.failure);

  final BankOrderFailure failure;

  @override
  String toString() => 'BankOrderException(${failure.name})';
}

/// Trạng thái đơn trên server: 'pending', 'underpaid', 'paid', 'refund'.
class BankOrderStatus {
  const BankOrderStatus({
    required this.status,
    required this.amount,
    required this.paidTotal,
  });

  final String status;
  final int amount;
  final int paidTotal;
}

/// Tạo đơn chuyển khoản và hỏi trạng thái trên server. Test dùng bản giả.
abstract interface class BankOrderService {
  /// true = chủ app duyệt tay; false = SePay báo tiền về, server tự duyệt.
  bool get isManual;

  /// Ném [BankOrderException] khi không tạo được.
  Future<BankOrder> create(String productId);

  /// Ném [BankOrderException] khi không hỏi được.
  Future<BankOrderStatus> status(String code);
}

/// Tự động: gọi Cloud Function `bankOrderCreate` / `bankOrderGet` (functions/index.js).
class FirebaseBankOrderService implements BankOrderService {
  FirebaseBankOrderService({this._functions});

  @override
  bool get isManual => false;

  final FirebaseFunctions? _functions;

  static const String region = 'asia-southeast1';

  FirebaseFunctions get _api =>
      _functions ?? FirebaseFunctions.instanceFor(region: region);

  @override
  Future<BankOrder> create(String productId) =>
      _call('bankOrderCreate', {'productId': productId}, BankOrder.fromMap);

  @override
  Future<BankOrderStatus> status(String code) => _call(
    'bankOrderGet',
    {'code': code},
    (m) => BankOrderStatus(
      status: m['status']! as String,
      amount: (m['amount']! as num).toInt(),
      paidTotal: ((m['paidTotal'] as num?) ?? 0).toInt(),
    ),
  );

  Future<T> _call<T>(
    String name,
    Map<String, Object?> data,
    T Function(Map<Object?, Object?>) parse,
  ) async {
    try {
      final result = await _api
          .httpsCallable(name)
          .call<Map<Object?, Object?>>(data);
      return parse(result.data);
    } on FirebaseFunctionsException catch (e) {
      throw BankOrderException(switch (e.code) {
        'already-exists' => BankOrderFailure.alreadyPremium,
        'failed-precondition' => BankOrderFailure.notConfigured,
        'resource-exhausted' => BankOrderFailure.tooManyOrders,
        'unauthenticated' => BankOrderFailure.notSignedIn,
        _ => BankOrderFailure.unknown,
      });
    } catch (_) {
      // Mạng lỗi, dữ liệu trả về sai kiểu...: không để trang quay mãi.
      throw const BankOrderException(BankOrderFailure.unknown);
    }
  }
}

/// Duyệt tay (như Lumora, gói Spark): app tạo đơn `bankOrders/{mã}` trên
/// Firestore, chủ app duyệt trong trang Quản trị. Quy tắc: firestore.rules.
class FirestoreBankOrderService implements BankOrderService {
  FirestoreBankOrderService({this._firestore, this._auth});

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;
  FirebaseAuth get _users => _auth ?? FirebaseAuth.instance;

  static const _letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const Duration _shownFor = Duration(minutes: 30);
  static const Duration _timeout = Duration(seconds: 15);

  @override
  bool get isManual => true;

  /// "PHM" + 8 ký tự, bỏ chữ dễ nhầm (0/O, 1/I). Phải khớp firestore.rules.
  static String makeCode([Random? random]) {
    final r = random ?? Random.secure();
    return 'PHM${List.generate(8, (_) => _letters[r.nextInt(_letters.length)]).join()}';
  }

  @override
  Future<BankOrder> create(String productId) async {
    if (!AppConfig.hasBankInfo) {
      throw const BankOrderException(BankOrderFailure.notConfigured);
    }
    final user = _users.currentUser;
    if (user == null) {
      throw const BankOrderException(BankOrderFailure.notSignedIn);
    }
    try {
      if ((await _db.doc('premium/${user.uid}').get().timeout(_timeout))
          .exists) {
        throw const BankOrderException(BankOrderFailure.alreadyPremium);
      }
      final code = makeCode();
      await _db
          .doc('bankOrders/$code')
          .set({
            'uid': user.uid,
            'email': user.email ?? '',
            'productId': productId,
            'amount': AppConfig.removeAdsBankPrice,
            'status': 'pending',
            'createdAt': FieldValue.serverTimestamp(),
          })
          .timeout(_timeout);
      return BankOrder(
        code: code,
        amount: AppConfig.removeAdsBankPrice,
        expires: DateTime.now().add(_shownFor),
        bin: AppConfig.bankBin,
        account: AppConfig.bankAccount,
        bank: AppConfig.bankName,
        owner: AppConfig.bankOwner,
      );
    } on BankOrderException {
      rethrow;
    } catch (_) {
      throw const BankOrderException(BankOrderFailure.unknown);
    }
  }

  @override
  Future<BankOrderStatus> status(String code) async {
    try {
      final snap = await _db
          .doc('bankOrders/$code')
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
      final status = '${snap.data()?['status'] ?? 'pending'}';
      final amount =
          (snap.data()?['amount'] as num?)?.toInt() ??
          AppConfig.removeAdsBankPrice;
      return BankOrderStatus(
        status: status,
        amount: amount,
        paidTotal: status == 'paid' ? amount : 0,
      );
    } catch (_) {
      throw const BankOrderException(BankOrderFailure.unknown);
    }
  }
}
