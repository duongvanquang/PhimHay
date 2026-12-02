import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../common/app_bank_order.dart';
import '../common/app_bank_status.dart';
import '../common/app_config.dart';
import '../common/app_durations.dart';
import '../common/app_firestore.dart';
import '../common/app_limits.dart';
import '../common/app_logs.dart';
import '../common/app_strings.dart';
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
  String toString() => AppLogs.bankOrderException(failure.name);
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

  static const String region = AppBankOrder.region;

  FirebaseFunctions get _api =>
      _functions ?? FirebaseFunctions.instanceFor(region: region);

  @override
  Future<BankOrder> create(String productId) => _call(
    AppBankOrder.createFunction,
    {AppFirestore.productId: productId},
    BankOrder.fromMap,
  );

  @override
  Future<BankOrderStatus> status(String code) => _call(
    AppBankOrder.getFunction,
    {AppFirestore.code: code},
    (m) => BankOrderStatus(
      status: m[AppFirestore.status]! as String,
      amount: (m[AppFirestore.amount]! as num).toInt(),
      paidTotal: ((m[AppFirestore.paidTotal] as num?) ?? AppLimits.none)
          .toInt(),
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
        AppBankOrder.errorAlreadyExists => BankOrderFailure.alreadyPremium,
        AppBankOrder.errorFailedPrecondition => BankOrderFailure.notConfigured,
        AppBankOrder.errorResourceExhausted => BankOrderFailure.tooManyOrders,
        AppBankOrder.errorUnauthenticated => BankOrderFailure.notSignedIn,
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

  @override
  bool get isManual => true;

  /// "PHM" + 8 ký tự, bỏ chữ dễ nhầm (0/O, 1/I). Phải khớp firestore.rules.
  static String makeCode([Random? random]) {
    final r = random ?? Random.secure();
    const letters = AppBankOrder.codeAlphabet;
    final suffix = List.generate(
      AppBankOrder.codeLength,
      (_) => letters[r.nextInt(letters.length)],
    ).join();
    return AppBankOrder.codePrefix + suffix;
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
      if ((await _db
              .doc(AppFirestore.premiumDoc(user.uid))
              .get()
              .timeout(AppDurations.apiTimeout))
          .exists) {
        throw const BankOrderException(BankOrderFailure.alreadyPremium);
      }
      final code = makeCode();
      await _db
          .doc(AppFirestore.bankOrderDoc(code))
          .set({
            AppFirestore.uid: user.uid,
            AppFirestore.email: user.email ?? AppStrings.empty,
            AppFirestore.productId: productId,
            AppFirestore.amount: AppConfig.removeAdsBankPrice,
            AppFirestore.status: AppBankStatus.pending,
            AppFirestore.createdAt: FieldValue.serverTimestamp(),
          })
          .timeout(AppDurations.apiTimeout);
      return BankOrder(
        code: code,
        amount: AppConfig.removeAdsBankPrice,
        expires: DateTime.now().add(AppDurations.bankOrderShown),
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
          .doc(AppFirestore.bankOrderDoc(code))
          .get(const GetOptions(source: Source.server))
          .timeout(AppDurations.apiTimeout);
      final status =
          (snap.data()?[AppFirestore.status] ?? AppBankStatus.pending)
              .toString();
      final amount =
          (snap.data()?[AppFirestore.amount] as num?)?.toInt() ??
          AppConfig.removeAdsBankPrice;
      return BankOrderStatus(
        status: status,
        amount: amount,
        paidTotal: status == AppBankStatus.paid ? amount : AppLimits.none,
      );
    } catch (_) {
      throw const BankOrderException(BankOrderFailure.unknown);
    }
  }
}
