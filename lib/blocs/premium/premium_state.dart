import 'package:equatable/equatable.dart';

/// free = đang có quảng cáo; busy = đang chờ cửa hàng; premium = đã gỡ quảng cáo.
enum PremiumStatus { free, busy, premium }

class PremiumState extends Equatable {
  const PremiumState({
    this.status = PremiumStatus.free,
    this.price,
    this.message,
  });

  final PremiumStatus status;

  /// Giá đọc từ cửa hàng; null = chưa mở bán (chưa tạo sản phẩm, máy ảo...).
  final String? price;

  /// Thông báo cho người dùng sau một thao tác. Tự xóa ở lần đổi trạng thái sau.
  final String? message;

  bool get isPremium => status == PremiumStatus.premium;
  bool get isBusy => status == PremiumStatus.busy;

  /// Bấm được nút mua. Chưa có giá thì bấm vào sẽ hỏi lại cửa hàng.
  bool get canBuy => status == PremiumStatus.free;

  PremiumState copyWith({
    PremiumStatus? status,
    String? price,
    String? message,
  }) => PremiumState(
    status: status ?? this.status,
    price: price ?? this.price,
    message: message,
  );

  @override
  List<Object?> get props => [status, price, message];
}
