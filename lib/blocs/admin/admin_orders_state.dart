import 'package:equatable/equatable.dart';

import '../../models/admin_order.dart';
import '../../common/app_strings.dart';

/// Trang Quản trị: đơn chờ duyệt, ô tìm kiếm, đơn đang xử lý, thông báo.
class AdminOrdersState extends Equatable {
  const AdminOrdersState({
    this.isLoading = true,
    this.orders = const [],
    this.query = AppStrings.empty,
    this.busyCode,
    this.message,
  });

  final bool isLoading;
  final List<AdminOrder> orders;
  final String query;

  /// Mã đơn đang duyệt / từ chối (khóa nút).
  final String? busyCode;

  /// Thông báo một lần (SnackBar).
  final String? message;

  /// Đơn hiện ra: lọc theo mã hoặc email, mới nhất trước.
  List<AdminOrder> get visible {
    final q = query.trim().toUpperCase();
    final list =
        orders
            .where(
              (o) =>
                  q.isEmpty ||
                  o.code.toUpperCase().contains(q) ||
                  o.email.toUpperCase().contains(q),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  AdminOrdersState copyWith({
    bool? isLoading,
    List<AdminOrder>? orders,
    String? query,
    String? Function()? busyCode,
    String? message,
  }) => AdminOrdersState(
    isLoading: isLoading ?? this.isLoading,
    orders: orders ?? this.orders,
    query: query ?? this.query,
    busyCode: busyCode == null ? this.busyCode : busyCode(),
    message: message,
  );

  @override
  List<Object?> get props => [
    isLoading,
    [for (final o in orders) o.code],
    query,
    busyCode,
    message,
  ];
}
