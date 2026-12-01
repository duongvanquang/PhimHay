import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/common/app_config.dart';
import 'package:flutter_2026/services/ad_service.dart';

void main() {
  test(
    'Bản debug luôn dùng mã banner test (không ra tiền, bấm thử thoải mái)',
    () {
      expect(
        AdService.bannerUnitIdFor(android: true, release: false),
        AppConfig.admobTestBannerAndroid,
      );
      expect(
        AdService.bannerUnitIdFor(android: false, release: false),
        AppConfig.admobTestBannerIos,
      );
    },
  );

  test('Bản release dùng mã banner thật của PhimHay', () {
    expect(
      AdService.bannerUnitIdFor(android: true, release: true),
      AppConfig.admobBannerAndroid,
    );
    expect(
      AdService.bannerUnitIdFor(android: false, release: true),
      AppConfig.admobBannerIos,
    );
    expect(
      AppConfig.admobBannerAndroid,
      isNot(AppConfig.admobTestBannerAndroid),
    );
    expect(AppConfig.admobBannerIos, isNot(AppConfig.admobTestBannerIos));
  });

  test('Quảng cáo tắt thì không tải banner', () async {
    expect(await const AdService.disabled().loadBanner(400), isNull);
  });
}
