import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/premium/premium_cubit.dart';
import '../blocs/premium/premium_state.dart';
import '../common/app_colors.dart';
import '../services/ad_service.dart';

/// Banner quảng cáo phía trên thanh tab.
/// Không chiếm chỗ khi: đã gỡ quảng cáo, quảng cáo đang tắt, hoặc tải lỗi.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  int? _width;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  Future<void> _load() async {
    final width = MediaQuery.sizeOf(context).width.truncate();
    final ads = context.read<AdService>();
    final isPremium = context.read<PremiumCubit>().state.isPremium;
    if (isPremium || _loading || width == _width) return;

    _loading = true;
    final ad = await ads.loadBanner(width);
    _loading = false;
    if (!mounted || context.read<PremiumCubit>().state.isPremium) {
      await ad?.dispose();
      return;
    }
    setState(() {
      _ad?.dispose();
      _ad = ad;
      _width = width;
    });
  }

  void _remove() {
    _ad?.dispose();
    setState(() {
      _ad = null;
      _width = null;
    });
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PremiumCubit, PremiumState>(
      listenWhen: (before, now) => before.isPremium != now.isPremium,
      listener: (_, state) => state.isPremium ? _remove() : _load(),
      child: _buildAd(),
    );
  }

  Widget _buildAd() {
    final ad = _ad;
    if (ad == null) return const SizedBox.shrink();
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
