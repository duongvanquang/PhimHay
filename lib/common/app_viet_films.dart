import '../models/media_type.dart';
import '../models/movie.dart';
import '../models/viet_film.dart';

/// Phim Việt Nam xem miễn phí, hàng "Phim Việt Nam xem miễn phí" + trang
/// "Xem tất cả". Mọi phim là bản TRỌN PHIM trên kênh YouTube của chủ sở hữu
/// bản quyền, phát bằng trình phát YouTube nhúng.
///
/// Kiểm tra 01/12/2026:
/// - TRẤN THÀNH TOWN (@TRANTHANHTOWN): mô tả kênh ghi "Youtube chính thức được
///   trực tiếp quản lý bởi MC Trấn Thành" (cùng METUB Network); lấy 4 bản
///   đầy đủ (Bố Già web drama, Hẻm Cụt, Tui Là Tư Hậu, The Call), bỏ tập lẻ,
///   liveshow, tiểu phẩm. Phim điện ảnh của Trấn Thành (Bố Già 2021, Nhà Bà Nữ,
///   Mai, Bộ Tứ Báo Thủ...) không có bản miễn phí hợp pháp.
/// - Viện Phim Việt Nam (@vienphimvietnam5184): mô tả kênh ghi bản quyền thuộc
///   Viện Phim Việt Nam; 9 phim điện ảnh đăng 07/2021.
/// - HTVC Mê Phim (@HTVCMePhim), Kho Phim HTV (@KhoPhimHTV): mô tả kênh ghi phim
///   thuộc kho phim của Đài Truyền hình TP.HCM (HTV); lấy phim truyện có tên rõ
///   ràng, dài ≥ 60 phút, không phải từng tập phim bộ / clip cắt.
/// - Mọi video cho phép nhúng (YouTube oEmbed 200).
/// Bỏ phim có tên mang nội dung tình dục. Không dùng bản do người khác đăng lại
/// (không rõ bản quyền). Kênh HTV đăng / gỡ video thường xuyên: video bị gỡ thì
/// trình phát YouTube báo không xem được.
class AppVietFilms {
  AppVietFilms._();

  static const String tranThanh = 'TRẤN THÀNH TOWN (kênh của Trấn Thành)';
  static const String vienPhim = 'Viện Phim Việt Nam';
  static const String htvc = 'HTVC Mê Phim (Đài Truyền hình TP.HCM)';
  static const String htv = 'Kho Phim HTV (Đài Truyền hình TP.HCM)';

  static const List<VietFilm> films = [
    // Trấn Thành (bản đầy đủ do chính kênh đăng; không rõ năm phát hành gốc).
    VietFilm(
      youtubeId: 'oA-BhGNK7qw',
      title: 'Bố Già (Web Drama)',
      channel: tranThanh,
    ),
    VietFilm(youtubeId: 'TnMrrg9ssXA', title: 'Hẻm Cụt', channel: tranThanh),
    VietFilm(
      youtubeId: 'Xi9yUx8Gm94',
      title: 'Tui Là Tư Hậu',
      channel: tranThanh,
    ),
    VietFilm(
      youtubeId: 'ViiVWsTIGAY',
      title: 'The Call – Cuộc Gọi Giữa Đêm',
      channel: tranThanh,
    ),
    VietFilm(
      youtubeId: '-Wu55EY9Cj0',
      title: 'Cuộc Đời Của Yến',
      channel: vienPhim,
      year: 2015,
      tmdbId: 405114,
    ),
    VietFilm(
      youtubeId: '0ydYmbQxfjQ',
      title: 'Đừng Đốt',
      channel: vienPhim,
      year: 2009,
      tmdbId: 229557,
    ),
    VietFilm(
      youtubeId: 'EekirrxwHWQ',
      title: 'Mùa Ổi',
      channel: vienPhim,
      year: 2001,
      tmdbId: 276689,
    ),
    VietFilm(
      youtubeId: '5QnUoIiWKAk',
      title: 'Nhà Tiên Tri',
      channel: vienPhim,
      year: 2015,
      tmdbId: 997613,
    ),
    VietFilm(
      youtubeId: 'aPwIEWDY2Xg',
      title: 'Nhìn Ra Biển Cả',
      channel: vienPhim,
      year: 2010,
    ),
    VietFilm(
      youtubeId: 'HQeoaNgNExY',
      title: 'Mặt Trận Không Tiếng Súng',
      channel: vienPhim,
      year: 2000,
    ),
    VietFilm(
      youtubeId: '-_28TiBzFPM',
      title: 'Chung Cư',
      channel: vienPhim,
      year: 1999,
      tmdbId: 270398,
    ),
    VietFilm(
      youtubeId: '9L0NV2-LiZE',
      title: 'Lương Tâm Bé Bỏng',
      channel: vienPhim,
      year: 1993,
    ),
    VietFilm(
      youtubeId: '8bsP5wz3Zu8',
      title: 'Dòng Sông Hoa Trắng',
      channel: vienPhim,
      year: 1989,
      tmdbId: 1603760,
    ),
    VietFilm(
      youtubeId: 'gQf1poxvgIY',
      title: 'Lật Ngược Tình Thế',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'UklZwmKRJcE',
      title: 'Ông Trùm Trốn Thoát',
      channel: htv,
    ),
    VietFilm(
      youtubeId: 'TH2ajUCzELQ',
      title: 'Thóa Mạ Con Chồng',
      channel: htvc,
    ),
    VietFilm(youtubeId: 'fZ69ue-GzZg', title: 'Phản Bội Đại Ca', channel: htv),
    VietFilm(youtubeId: '40Vli9aJNNU', title: 'Kẻ Thế Mạng', channel: htvc),
    VietFilm(
      youtubeId: 'vdmak3Pjh8I',
      title: 'Giang Hồ Tranh Địa Bàn',
      channel: htv,
    ),
    VietFilm(
      youtubeId: 'mI7J60xynJ0',
      title: 'Lừa Gạt Đoạt Tình',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'k9K5WzEWY7M',
      title: '2 Băng Đảng Chạm Trán',
      channel: htv,
    ),
    VietFilm(
      youtubeId: '6CKGMOCOUnA',
      title: 'Núp Bóng Hình Sự Buôn Người',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: '-CpqEPJDpQM',
      title: 'Truy Sát Trong Bệnh Viện',
      channel: htv,
    ),
    VietFilm(
      youtubeId: 'asyOA4rxCpI',
      title: 'Đoạt Mạng Bịt Miệng',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'Yjpub0A9Tk8',
      title: 'Chị Đại Dạy Dỗ Đàn Em',
      channel: htv,
    ),
    VietFilm(
      youtubeId: 'M7kKtyIL17k',
      title: 'Chơi Khăm Rể Hại Con Chồng',
      channel: htvc,
    ),
    VietFilm(youtubeId: 'amtq1y8Qib4', title: 'Bẫy Tình Đại Gia', channel: htv),
    VietFilm(
      youtubeId: 'g6NG-b74RQg',
      title: 'Đường Dây Buôn Người',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'o7ca0SEkWyw',
      title: 'Đánh Ghen Nhầm Người',
      channel: htv,
    ),
    VietFilm(youtubeId: '0g43Wgfk2Hk', title: 'Đứa Con Sa Đọa', channel: htvc),
    VietFilm(
      youtubeId: 'Jbs--sQ8ZEc',
      title: 'So Trình Chị Đại Nhà Giam',
      channel: htv,
    ),
    VietFilm(youtubeId: 'YjLvBn8h5Ew', title: 'Hại Vợ Sảy Thai', channel: htvc),
    VietFilm(
      youtubeId: 'l2gDnmruVU4',
      title: 'Bán Thận Hóa Điên',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'QAXM_8B0eVI',
      title: 'Địa Ngục Chồng Hèn',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'ocPzA6p3ecQ',
      title: 'Cha Dượng Sở Khanh',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'W-rVAql6tuM',
      title: 'Xúi Con Rể Bỏ Vợ',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: '4ibXBGRYMKA',
      title: 'Đời Người Cay Đắng',
      channel: htvc,
    ),
    VietFilm(youtubeId: 'mCrgE95bKkk', title: 'Dì Ghẻ Trắc Nết', channel: htvc),
    VietFilm(
      youtubeId: 'LieVZ3dP4WE',
      title: 'Nữ Sinh Bị Sát Hại',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'vVO929xTQEw',
      title: 'Một Đời Trôi Nổi',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: '_Px5MfSWmMw',
      title: 'Bêu Xấu Con Chồng',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: '1nm9A1sdlz4',
      title: 'Chuyên Án Nữ Sinh Giao Hàng',
      channel: htvc,
    ),
    VietFilm(youtubeId: 'hZSWZ9IIBdQ', title: 'Trốn Đi Biệt Xứ', channel: htvc),
    VietFilm(
      youtubeId: 'uMjFJociQkU',
      title: 'Sát Hại Nhân Tình',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'XmXt3Vpsrag',
      title: 'Bỏ Trốn Bị Ngược Đãi',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'ywz3R-dyf_U',
      title: 'Bịt Miệng Nhân Chứng',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'dwUdiOiD-AI',
      title: 'Hẩm Hiu Phận Hèn',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: '9SmfE_nlIaQ',
      title: 'Ngày Tàn Kẻ Tạo Phản',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'l9_2MScWko0',
      title: 'Cấm Đoán Nghiệp Duyên',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: '0Pn4V-NemYM',
      title: 'Phản Bội Ông Trùm',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'AWxH1z0ZBtE',
      title: 'Ép Duyên Chồng Giàu',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'ziR0o--E32Y',
      title: 'Chuyến Hàng Triệu Đô',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'gsETapwTryY',
      title: 'Kẻ Không Danh Phận',
      channel: htvc,
    ),
    VietFilm(youtubeId: 'dxFgdhu4b1U', title: 'Kẻ Trùm Lộ Diện', channel: htvc),
    VietFilm(youtubeId: 'rz5XlvNxxLo', title: 'Ra Tay Trừ Khử', channel: htvc),
    VietFilm(
      youtubeId: '2Hu6CDsLMmE',
      title: 'Nghiệp Quả Thất Đức',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'Jj_SLXkvn1g',
      title: 'Khống Chế Con Tin',
      channel: htvc,
    ),
    VietFilm(youtubeId: 'UxRjaPoM-F4', title: 'Bức Tử Dâu Bầu', channel: htvc),
    VietFilm(
      youtubeId: 'tlpWcZQM6KU',
      title: 'Ám Sát Trong Bệnh Viện',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'zgH4VAKMuuc',
      title: 'Gài Bẫy Ngoại Tình',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'PuxKghBrIq4',
      title: 'Cầu Thủ Bị Thủ Tiêu',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: '9f2fyRTKolY',
      title: 'Báo Ứng Trả Nghiệp',
      channel: htvc,
    ),
    VietFilm(
      youtubeId: 'dZAX1z4-xJE',
      title: 'Chuyên Án Bán Độ',
      channel: htvc,
    ),
    VietFilm(youtubeId: 'olp8-DcUEoA', title: 'Bóng Đêm Tội Ác', channel: htvc),
    VietFilm(
      youtubeId: 'ZzcimIKxvfU',
      title: 'Chồng Điên Lên Cơn',
      channel: htvc,
    ),
  ];

  /// Bản trọn phim Việt của [movie] (phim lẻ TMDB), hoặc null nếu không có.
  static VietFilm? forMovie(Movie movie) {
    if (movie.mediaType != MediaType.movie) return null;
    for (final film in films) {
      if (film.tmdbId == movie.id) return film;
    }
    return null;
  }
}
