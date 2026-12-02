# Lưu "Danh sách của tôi" theo tài khoản — thiết kế ngắn

Ngày: 2026-12-02. Người dùng đã duyệt ("Duyệt, làm đi").

## Vì sao

`MyListCubit` chỉ giữ danh sách trong bộ nhớ: tắt app là mất. Danh sách cũng
dùng chung cả app, đăng xuất không xóa, nên tài khoản B đăng nhập trên cùng máy
thấy phim A đã lưu. Nhắc ngày ra mắt dựa vào danh sách này.

## Mục tiêu / không làm

- Mục tiêu: phim đã lưu còn sau khi tắt app, cài lại app, đổi máy; mỗi tài khoản
  một danh sách riêng; nhắc ra mắt đi theo tài khoản.
- Không làm: số sao đã chấm (`UserRatingsCubit`, cũng chỉ trong bộ nhớ) — làm sau
  cùng cách.
- Không được: ghi danh sách của người khác; đọc danh sách của người khác.

## Cách làm (đã chọn)

| Cách | Đổi lại | Chọn? |
|------|---------|-------|
| Firestore, mỗi phim một tài liệu `users/{uid}/myList/{movie.key}` | Đồng bộ nhiều máy, cache offline sẵn; cần quy tắc bảo mật + deploy | **Chọn** |
| Một tài liệu chứa cả mảng | Giới hạn 1 MB, hai máy ghi đè nhau | Không |
| SharedPreferences trên máy | Mất khi xóa app, không sang máy khác, phải tự tách theo tài khoản | Không |

## Thiết kế

- Tài liệu `users/{uid}/myList/{key}` (`key` = `Movie.key`, ví dụ `movie-123`,
  `tv-456`). Trường: `id` (int), `mediaType` (`movie`/`tv`), `title`,
  `originalTitle?`, `description`, `rating` (số), `releaseDate?` (chuỗi
  `yyyy-MM-dd`, chỉ ngày), `genres` (mảng chuỗi), `runtimeMinutes?`, `isAdult`,
  `posterPath?`, `backdropPath?`, `savedAt` (timestamp giờ máy — để xếp ngay cả
  lúc offline). Đủ để hiện thẻ phim + hẹn nhắc mà không gọi TMDB.
- `MyListRepository`: `watch(uid)` (mới lưu trước), `save(uid, movie, savedAt)`,
  `remove(uid, key)`. Bản thật Firestore; test dùng bản giả.
- `MyListCubit` nghe đổi tài khoản (như `PremiumCubit`): đăng nhập → tải danh
  sách của tài khoản; đăng xuất / đổi tài khoản → về rỗng ngay.
  `toggle` đổi giao diện ngay rồi ghi; ghi lỗi → trả về danh sách máy chủ và
  báo "Không lưu được" (trả `false`).
- Nhắc: bộ điều phối thông báo tự nghe `MyListCubit` (cấp app, không phụ thuộc
  trang chủ) và tự nhớ danh sách trước → đăng xuất hủy nhắc tài khoản cũ, đăng
  nhập hẹn theo danh sách mới. Các lần đổi danh sách chạy lần lượt (Firestore
  bắn nhiều bản liền nhau: cache rồi máy chủ).
- Sau review: mỗi lần danh sách đổi, hủy MỌI nhắc còn treo của phim không có
  trong danh sách mới (không chỉ phim vừa bỏ lưu); đổi tài khoản luôn báo một
  danh sách rỗng mới. Phim chưa tải xong thông tin (chưa có tên, vd mở từ thông
  báo) thì không lưu.
- Quy tắc Firestore: chỉ chủ tài khoản đọc / ghi / xóa; khóa đúng mẫu và khớp
  `mediaType-id`; đúng trường, đúng kiểu, giới hạn độ dài. Thử bằng
  `npm run test:rules`.
- Chưa kết nối Firebase thì không ai đăng nhập được (`AuthGate`) nên không cần
  bản lưu trong bộ nhớ dự phòng (sửa lại so với bản trình bày: điều kiện đó
  không xảy ra).

## Để người xây quyết

Tên chuỗi thông báo lỗi, chỗ đặt mã chuyển đổi Movie ↔ Firestore, cách giả lập
lỗi trong test.
