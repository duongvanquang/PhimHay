import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../common/app_config.dart';

/// Quảng cáo Google AdMob. Chỉ chạy trên Android / iOS;
/// web, máy tính và test thì tắt ([AdService.disabled]).
class AdService {
  AdService() : enabled = !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  const AdService.disabled() : enabled = false;

  final bool enabled;

  String get _bannerUnitId =>
      bannerUnitIdFor(android: Platform.isAndroid, release: kReleaseMode);

  /// Mã banner thật chỉ dùng ở bản release; còn lại dùng mã test của Google.
  @visibleForTesting
  static String bannerUnitIdFor({
    required bool android,
    required bool release,
  }) {
    if (!release) {
      return android
          ? AppConfig.admobTestBannerAndroid
          : AppConfig.admobTestBannerIos;
    }
    return android ? AppConfig.admobBannerAndroid : AppConfig.admobBannerIos;
  }

  /// Gọi 1 lần lúc mở app.
  Future<void> init() async {
    if (enabled) await MobileAds.instance.initialize();
  }

  /// Tải 1 banner vừa chiều rộng [width]. null nếu đang tắt hoặc tải lỗi.
  Future<BannerAd?> loadBanner(int width) async {
    if (!enabled) return null;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null) return null;

    final loaded = Completer<BannerAd?>();
    await BannerAd(
      adUnitId: _bannerUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => loaded.complete(ad as BannerAd),
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          loaded.complete(null);
        },
      ),
    ).load();
    return loaded.future;
  }
}
