import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/app_strings.dart';
import '../../common/app_limits.dart';
import '../../services/premium_repository.dart';
import '../../services/premium_store.dart';
import 'premium_state.dart';

/// Gói "Gỡ quảng cáo" (mua 1 lần) gắn với TÀI KHOẢN đăng nhập:
/// - Đọc quyền của tài khoản hiện tại từ [PremiumRepository] (Firestore).
/// - Cửa hàng báo mua / khôi phục → gắn giao dịch vào tài khoản đó.
///   Một giao dịch chỉ thuộc một tài khoản.
class PremiumCubit extends Cubit<PremiumState> {
  PremiumCubit({
    required this._store,
    required this._repository,
    required this._userIds,
    this._initialUserId,
  }) : super(const PremiumState());

  final PremiumStore _store;
  final PremiumRepository _repository;
  final Stream<String?> _userIds;
  final String? _initialUserId;

  StreamSubscription<PurchaseEvent>? _events;
  StreamSubscription<String?>? _users;
  StreamSubscription<bool>? _ownership;

  String? _uid;

  /// Đã từng có tài khoản đăng nhập trong lần mở app này chưa.
  bool _seenUser = false;

  /// Giao dịch cửa hàng gửi lại lúc mở app, trước khi biết tài khoản.
  PurchaseEvent? _pending;

  /// Số giao dịch đang ghi lên máy chủ.
  int _claiming = AppLimits.none;

  /// Gọi 1 lần lúc mở app: nghe cửa hàng, nghe đổi tài khoản, lấy giá.
  Future<void> init() async {
    _events ??= _store.events.listen(_onEvent);
    _users ??= _userIds.listen(_onUser);
    _onUser(_initialUserId);
    final product = await _store.loadProduct();
    if (product != null && !isClosed) {
      emit(state.copyWith(status: state.status, price: product.price));
    }
  }

  void _onUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _ownership?.cancel();
    _ownership = null;

    if (uid == null) {
      // Đăng xuất: không giữ giao dịch nào để tài khoản sau không nhận nhầm.
      if (_seenUser) _pending = null;
      if (!isClosed) emit(state.copyWith(status: PremiumStatus.free));
      return;
    }

    _seenUser = true;
    if (!isClosed && state.isPremium) {
      emit(state.copyWith(status: PremiumStatus.free));
    }
    _ownership = _repository.watch(uid).listen((owned) {
      if (isClosed || uid != _uid) return;
      if (owned) {
        emit(state.copyWith(status: PremiumStatus.premium));
      } else if (state.isPremium) {
        emit(state.copyWith(status: PremiumStatus.free));
      }
    });

    final pending = _pending;
    _pending = null;
    if (pending != null) unawaited(_claim(uid, pending));
  }

  Future<void> buy() async {
    if (_uid == null) {
      emit(state.copyWith(message: AppStrings.loginToBuy));
      return;
    }
    if (!state.canBuy) return;
    emit(state.copyWith(status: PremiumStatus.busy));
    if (state.price == null) {
      // Lúc mở app chưa lấy được gói (mất mạng, cửa hàng chưa có): hỏi lại.
      final product = await _store.loadProduct();
      if (isClosed) return;
      if (product == null) {
        emit(
          state.copyWith(
            status: PremiumStatus.free,
            message: AppStrings.storeUnavailable,
          ),
        );
        return;
      }
      emit(state.copyWith(status: PremiumStatus.busy, price: product.price));
    }
    final opened = await _store.buy();
    if (!opened && !isClosed && state.isBusy) {
      emit(
        state.copyWith(
          status: PremiumStatus.free,
          message: AppStrings.purchaseFailed,
        ),
      );
    }
  }

  Future<void> restore() async {
    if (_uid == null) {
      emit(state.copyWith(message: AppStrings.loginToBuy));
      return;
    }
    if (state.isBusy || state.isPremium) return;
    emit(state.copyWith(status: PremiumStatus.busy));
    await _store.restore();
    // Không có giao dịch cũ thì cửa hàng không gửi gì về.
    if (!isClosed && state.isBusy && _claiming == AppLimits.none) {
      emit(
        state.copyWith(
          status: PremiumStatus.free,
          message: AppStrings.restoreChecked,
        ),
      );
    }
  }

  void _onEvent(PurchaseEvent event) {
    switch (event.outcome) {
      case PurchaseOutcome.purchased:
        final uid = _uid;
        if (uid != null) {
          unawaited(_claim(uid, event));
        } else if (!_seenUser) {
          _pending = event;
        }
      case PurchaseOutcome.pending:
        _backToFree(AppStrings.purchasePending);
      case PurchaseOutcome.canceled:
        _backToFree(null);
      case PurchaseOutcome.failed:
        _backToFree(AppStrings.purchaseFailed);
    }
  }

  Future<void> _claim(String uid, PurchaseEvent event) async {
    final key = event.purchaseKey;
    if (key == null) {
      // Không biết mã giao dịch thì không ghi (tránh mọi giao dịch dùng chung 1 mã).
      if (uid == _uid) _backToFree(AppStrings.purchaseSaveFailed);
      return;
    }
    _claiming++;
    try {
      final ClaimResult result;
      try {
        result = await _repository.claim(
          uid: uid,
          purchaseKey: key,
          productId: event.productId ?? AppStrings.empty,
          platform: event.platform ?? AppStrings.empty,
        );
      } catch (_) {
        // Không lưu được (mất mạng, lỗi lạ): KHÔNG báo cửa hàng "đã giao hàng",
        // để lần mở app sau cửa hàng gửi lại và thử lưu lần nữa.
        if (!isClosed && uid == _uid) {
          _backToFree(AppStrings.purchaseSaveFailed);
        }
        return;
      }
      // Đã lưu xong (hoặc giao dịch thuộc tài khoản khác): báo cửa hàng.
      // Thư viện cửa hàng lỗi ở bước này thì vẫn phải hiện kết quả cho người dùng.
      try {
        await event.complete?.call();
      } catch (_) {}
      if (isClosed || uid != _uid) return;
      switch (result) {
        case ClaimResult.granted:
          emit(
            state.copyWith(
              status: PremiumStatus.premium,
              message: AppStrings.purchaseSuccess,
            ),
          );
        case ClaimResult.ownedByOther:
          _backToFree(AppStrings.purchaseOwnedByOther);
      }
    } finally {
      _claiming--;
    }
  }

  void _backToFree(String? message) {
    if (isClosed || state.isPremium) return;
    emit(state.copyWith(status: PremiumStatus.free, message: message));
  }

  @override
  Future<void> close() async {
    await _events?.cancel();
    await _users?.cancel();
    await _ownership?.cancel();
    await _store.dispose();
    return super.close();
  }
}
