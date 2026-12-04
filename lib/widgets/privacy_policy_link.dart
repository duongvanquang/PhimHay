import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../common/app_config.dart';
import '../common/app_messages.dart';
import '../common/app_strings.dart';
import '../common/app_text_styles.dart';

/// Nút mở trang Chính sách bảo mật trên trình duyệt.
class PrivacyPolicyLink extends StatelessWidget {
  const PrivacyPolicyLink({super.key});

  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(AppConfig.privacyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
    } on Exception {
      opened = false;
    }
    if (!opened && context.mounted) {
      AppMessages.show(context, AppStrings.linkOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _open(context),
      icon: const Icon(Icons.privacy_tip_outlined),
      label: const Text(AppStrings.privacyPolicy, style: AppTextStyles.link),
    );
  }
}
