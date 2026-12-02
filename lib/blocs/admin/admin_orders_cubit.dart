import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/app_strings.dart';
import '../../common/app_logs.dart';
import '../../models/admin_order.dart';
import '../../services/admin_repository.dart';
import 'admin_orders_state.dart';

/// Danh sách đơn chuyển khoản chờ duyệt (giống Lumora).
class AdminOrdersCubit extends Cubit<AdminOrdersState> {
  AdminOrdersCubit(this._repository, this._adminUid)
    : super(const AdminOrdersState()) {
    _subscription = _repository.watchPending().listen(
      (orders) {
        if (!isClosed) emit(state.copyWith(isLoading: false, orders: orders));
      },
      onError: (Object e) {
        debugPrint(AppLogs.adminOrdersLoadFailed(e));
        if (!isClosed) {
          emit(
            state.copyWith(
              isLoading: false,
              message: AppStrings.adminLoadFailed,
            ),
          );
        }
      },
    );
  }

  final AdminRepository _repository;
  final String _adminUid;
  late final StreamSubscription<List<AdminOrder>> _subscription;

  void search(String query) => emit(state.copyWith(query: query));

  Future<void> approve(AdminOrder order) => _run(
    order,
    () => _repository.approve(order, _adminUid),
    AppStrings.adminApproved(order.code),
  );

  Future<void> reject(AdminOrder order) => _run(
    order,
    () => _repository.reject(order, _adminUid),
    AppStrings.adminRejected(order.code),
  );

  Future<void> _run(
    AdminOrder order,
    Future<void> Function() task,
    String done,
  ) async {
    if (state.busyCode != null) return;
    emit(state.copyWith(busyCode: () => order.code));
    String message;
    try {
      await task();
      message = done;
    } on OrderHandled {
      message = AppStrings.adminHandled;
    } on BuyerAlreadyPremium {
      message = AppStrings.adminBuyerPremium;
    } catch (e) {
      debugPrint(AppLogs.adminOrderActionFailed(e));
      message = AppStrings.adminFailed;
    }
    if (!isClosed) emit(state.copyWith(busyCode: () => null, message: message));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
