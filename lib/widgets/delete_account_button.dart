import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';
import '../common/app_messages.dart';
import '../common/app_strings.dart';
import '../services/account_deletion_service.dart';
import '../services/auth_failure.dart';
import 'delete_account_dialog.dart';

/// Nút "Xóa tài khoản" trong bảng tài khoản: hỏi xác nhận rồi xóa.
class DeleteAccountButton extends StatefulWidget {
  const DeleteAccountButton({super.key});

  @override
  State<DeleteAccountButton> createState() => _DeleteAccountButtonState();
}

class _DeleteAccountButtonState extends State<DeleteAccountButton> {
  bool _deleting = false;

  Future<void> _delete() async {
    final service = context.read<AccountDeletionService>();
    if (!await DeleteAccountDialog.show(context)) return;
    if (!mounted) return;

    setState(() => _deleting = true);
    try {
      await service.deleteAccount();
      if (!mounted) return;
      AppMessages.show(context, AppStrings.deleteAccountDone);
      Navigator.of(context).maybePop();
    } on AuthFailure catch (e) {
      if (mounted) AppMessages.show(context, e.message);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _deleting ? null : _delete,
      style: TextButton.styleFrom(foregroundColor: AppColors.error),
      icon: const Icon(Icons.delete_forever_outlined),
      label: const Text(AppStrings.deleteAccount),
    );
  }
}
