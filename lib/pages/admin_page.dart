import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/admin/admin_access_cubit.dart';
import '../blocs/admin/admin_orders_cubit.dart';
import '../services/admin_repository.dart';
import '../widgets/admin_orders_view.dart';
import '../common/app_strings.dart';

/// Trang Quản trị: chủ app xem app ngân hàng rồi duyệt / từ chối đơn chuyển khoản.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const AdminPage()));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => AdminOrdersCubit(
        ctx.read<AdminRepository>(),
        ctx.read<AdminAccessCubit>().state.uid ?? AppStrings.empty,
      ),
      child: const AdminOrdersView(),
    );
  }
}
