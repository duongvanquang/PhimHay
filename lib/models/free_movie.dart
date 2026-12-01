import 'package:equatable/equatable.dart';

import '../common/app_strings.dart';

/// Nơi có bản phim miễn phí hợp pháp. [label] để ghi nguồn trên trang phát.
enum FreeMovieSite {
  wikimediaCommons(AppStrings.siteWikimediaCommons),
  internetArchive(AppStrings.siteInternetArchive);

  const FreeMovieSite(this.label);

  final String label;
}

/// Bản trọn phim miễn phí hợp pháp: link phát [uri], lấy từ [site].
class FreeMovie extends Equatable {
  const FreeMovie({required this.uri, required this.site});

  final Uri uri;
  final FreeMovieSite site;

  @override
  List<Object?> get props => [uri, site];
}
