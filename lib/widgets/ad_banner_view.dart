import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../common/app_colors.dart';

/// Một banner quảng cáo đã tải xong, căn giữa trên nền tối, cao đúng cỡ
/// quảng cáo.
class AdBannerView extends StatelessWidget {
  const AdBannerView({super.key, required this.ad});

  final BannerAd ad;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: SizedBox(
        width: double.infinity,
        height: ad.size.height.toDouble(),
        child: Center(
          child: SizedBox(
            width: ad.size.width.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ),
      ),
    );
  }
}
