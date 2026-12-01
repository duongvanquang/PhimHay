import '../models/free_movie.dart';
import '../models/media_type.dart';
import '../models/movie.dart';
import '../services/internet_archive_api.dart';
import '../services/wikimedia_commons_api.dart';

/// Nơi DUY NHẤT để lấy link xem phim đầy đủ, phát NGAY TRONG APP.
///
/// Chỉ dùng nguồn hợp pháp miễn phí: phim public domain (phim cũ / kinh điển)
/// 1. Internet Archive: file MP4 H.264, máy nào cũng phát được (kể cả
///    simulator). Tìm theo tên gốc + năm.
/// 2. Wikimedia Commons: dự phòng khi Archive không có / phát lỗi. Khớp ĐÚNG
///    mã TMDB, nhưng chỉ có bản MPEG-4 Part 2 360p (simulator iOS hiện màn hình
///    xanh; iPhone thật hỗ trợ định dạng này).
/// Phim mới không có bản miễn phí hợp pháp → danh sách rỗng, nút Play phát
/// trailer.
///
/// Khi có server phim của bạn (có quyền phát): thêm nguồn trong [findFullMovies].
class MovieSourceRepository {
  MovieSourceRepository({
    WikimediaCommonsApi? commons,
    InternetArchiveApi? archive,
  }) : _commons = commons ?? WikimediaCommonsApi(),
       _archive = archive ?? InternetArchiveApi();

  final WikimediaCommonsApi _commons;
  final InternetArchiveApi _archive;
  final Map<String, List<FreeMovie>> _cache = {};

  /// Phim ra từ năm này trở về trước mới có thể đã hết bản quyền (tại Mỹ, phim
  /// 1930–1977 hết bản quyền nếu không gia hạn). Phim mới hơn gần như chắc chắn
  /// còn bản quyền dù ai đó gắn nhãn public domain → không tìm.
  static const int lastPublicDomainYear = 1977;

  /// Phim có thể có bản miễn phí hợp pháp (để nút Play hiện "Xem phim").
  static bool mayHaveFreeVersion(Movie movie) {
    final year = movie.releaseDate?.year;
    return movie.mediaType == MediaType.movie &&
        !movie.isUpcoming &&
        year != null &&
        year <= lastPublicDomainYear;
  }

  /// Các bản trọn phim miễn phí của [movie], theo thứ tự nên phát (rỗng nếu
  /// không có). Bản đầu phát lỗi (mạng chặn, máy không giải mã được) thì trang
  /// phát tự chuyển sang bản sau. Hỏi hai nguồn song song để không chậm hơn.
  Future<List<FreeMovie>> findFullMovies(Movie movie) async {
    if (!mayHaveFreeVersion(movie)) return const [];
    final key = movie.key;
    final cached = _cache[key];
    if (cached != null) return cached;

    final (archive, commons) = await (
      _archive.findPublicDomainMovie(
        movie.originalTitle ?? movie.title,
        movie.releaseDate!.year,
      ),
      _commons.findFilm(movie.id),
    ).wait;
    return _cache[key] = [
      if (archive != null)
        FreeMovie(uri: archive, site: FreeMovieSite.internetArchive),
      if (commons != null)
        FreeMovie(uri: commons, site: FreeMovieSite.wikimediaCommons),
    ];
  }
}
