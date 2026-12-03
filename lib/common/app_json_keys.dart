/// Tên khóa / tham số dùng chung cho nhiều nguồn dữ liệu (TMDB, Firestore,
/// Internet Archive, Wikimedia, thông báo, danh sách phim, cửa hàng): khai báo
/// MỘT lần ở đây, các lớp khác trong common dùng lại.
class AppJsonKeys {
  AppJsonKeys._();

  static const String id = 'id';
  static const String title = 'title';
  static const String name = 'name';
  static const String year = 'year';
  static const String value = 'value';
  static const String genres = 'genres';
  static const String mediaType = 'mediaType';
  static const String query = 'query';
  static const String search = 'search';
  static const String json = 'json';
  static const String bank = 'bank';
}
