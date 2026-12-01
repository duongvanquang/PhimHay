# Thông báo phim mới — Thiết kế

Ngày: 01/12/2026 · App: PhimHay (Flutter, `flutter_2026`) · Firebase: `flutter-2026-f11f5`

## Mục đích

Người dùng được báo khi có phim mới để quay lại app xem. Chủ app yêu cầu cả ba
loại:

1. **Phim đã lưu ra rạp**: phim sắp chiếu người dùng lưu vào "Danh sách của tôi"
   → báo đúng ngày khởi chiếu.
2. **Có phim miễn phí mới**: khi chủ app thêm phim vào hàng phim miễn phí →
   báo cho mọi người.
3. **Phim mới ra rạp hằng tuần**: tự động mỗi tuần báo các phim mới chiếu rạp.

## Mục tiêu / không làm / tránh

- Mục tiêu: ba loại trên; người dùng bật/tắt được; bấm thông báo mở đúng phim;
  **chuông 🔔 trong app** có chấm đỏ số chưa xem và danh sách thông báo gần đây
  (chủ app yêu cầu "như mấy app thông thường").
- Không làm (lần này): gửi riêng từng người theo sở thích; email; lưu "Danh sách
  của tôi" hay lịch sử thông báo lên máy chủ (người mới cài không thấy thông báo
  cũ).
- Tránh: làm phiền (đẩy chung tối đa 1 lần/tuần cho phim ra rạp); gửi khi người
  dùng chưa cho phép; gửi dữ liệu cá nhân ra ngoài (chỉ dùng chủ đề chung, không
  lưu token theo tài khoản).

## Ràng buộc

- **Chưa có tài khoản Apple Developer trả phí** → chưa có khóa APNs → iPhone
  CHƯA nhận được thông báo ĐẨY. iPhone vẫn nhận thông báo HẸN GIỜ TRÊN MÁY (loại 1).
  Code đẩy cho iOS viết sẵn nhưng bỏ qua êm khi không có APNs; khi có tài khoản chỉ
  cần thêm khóa + bật quyền Push Notifications.
- **Hàm chạy định kỳ cần Firebase gói Blaze** (chủ app tự bật — liên quan thanh
  toán). Chưa bật thì hàm hằng tuần chưa deploy được; phần còn lại vẫn chạy.
- "Danh sách của tôi" hiện chỉ trong bộ nhớ (tắt app là mất). Lịch nhắc do hệ điều
  hành giữ nên vẫn báo đúng ngày sau khi tắt app.
- Mạng một số nhà mạng VN chặn TMDB qua DNS; hàm máy chủ chạy trên máy chủ Google
  nên không bị ảnh hưởng [Inference — chưa kiểm chứng].
- Tuân theo quy ước code hiện có: `material_ui`, Cubit, chuỗi trong `AppStrings`,
  hằng số trong `AppConfig`, TDD (test viết trước), dịch vụ bọc sau interface để
  test bằng bản giả.

## Các cách đã cân nhắc

| Cách | Ưu | Nhược | Chọn? |
|---|---|---|---|
| Chỉ thông báo trên máy (hẹn giờ + chạy nền kiểm tra phim mới) | Miễn phí, không máy chủ | iPhone chạy nền không đáng tin: phim mới có thể báo trễ nhiều ngày hoặc chỉ khi mở app | Không |
| **Đẩy Firebase (FCM) + hẹn giờ trên máy + hàm hằng tuần** | Báo đúng lúc cả khi app tắt; chủ app gửi tay được từ Firebase Console | Cần Blaze cho hằng tuần; iPhone cần Apple Developer cho đẩy | **Chọn** (chủ app chọn) |
| FCM nhưng gửi tay mỗi tuần (không Blaze) | Không cần Blaze | Phải tự soạn mỗi tuần | Không (dùng làm dự phòng khi chưa bật Blaze) |

## Thiết kế

### 1. Nhắc phim đã lưu ra rạp (trên máy)

- Gói `flutter_local_notifications` + `timezone`.
- Khi người dùng LƯU một phim (Danh sách của tôi) có `releaseDate` sau hôm nay và
  cài đặt "Nhắc khi phim đã lưu ra rạp" đang bật → hẹn thông báo **09:00 giờ máy**
  ngày khởi chiếu. Khi BỎ LƯU → hủy. Phim không có ngày / đã ra → không hẹn.
- Mã thông báo cố định theo phim (từ `movie.key`) để hủy / hẹn lại không trùng.
- Nội dung: tiêu đề "Phim đã ra rạp", thân "{tên phim} khởi chiếu hôm nay".
  Bấm → mở trang chi tiết phim đó.
- Xin quyền thông báo lần đầu cần hẹn (Android 13+, iOS). Từ chối → không hẹn,
  không hỏi lại liên tục.
- Logic hẹn giờ tách thành lớp thuần (tính thời điểm, quyết định hẹn/hủy) sau một
  interface lịch nhắc để test bằng bản giả.

### 2. Thông báo đẩy theo chủ đề (FCM)

- Gói `firebase_messaging`. Hai chủ đề chung: `free_movies`, `new_releases`.
- Cài đặt "Thông báo phim mới" bật → đăng ký cả hai chủ đề; tắt → hủy đăng ký.
  Mặc định: bật sau khi người dùng cho phép thông báo.
- App đang mở mà nhận tin (Android không tự hiện) → hiện bằng thông báo trên máy.
- Bấm thông báo: dữ liệu kèm `movieId` (+ `mediaType`, mặc định `movie`) → mở
  trang chi tiết; không có → mở trang chủ. Xử lý cả lúc app tắt hẳn (tin mở app).
- iOS khi không có APNs: không đăng ký chủ đề, không báo lỗi cho người dùng.
- Không lưu token lên Firestore (không cần vì gửi theo chủ đề).

### 3. Phim miễn phí mới (chủ app gửi)

- Chủ app gửi từ Firebase Console → Messaging → chủ đề `free_movies`, tùy chọn
  dữ liệu `movieId`. Viết hướng dẫn ngắn trong `docs/`.
- (Danh sách phim miễn phí vẫn nằm trong app; phim mới hiện sau khi người dùng
  cập nhật app. Chuyển danh sách lên Firestore là việc sau.)

### 4. Phim mới ra rạp hằng tuần (máy chủ)

- Cloud Function v2 `weeklyNewReleases`, `onSchedule` **thứ Hai 09:00
  `Asia/Ho_Chi_Minh`**.
- Gọi TMDB `/movie/now_playing?region=VN&language=vi-VN`; chọn tối đa **3** phim
  chưa từng báo (lưu mã đã báo trong Firestore `notifications/newReleases`
  `{ sentIds: [...] }`, chỉ máy chủ ghi). Không có phim mới → không gửi.
- Gửi tới chủ đề `new_releases`: tiêu đề "Phim mới ra rạp tuần này", thân là tên
  các phim; dữ liệu `movieId` của phim đầu.
- Khóa TMDB lưu dạng secret `TMDB_API_KEY` (chủ app tự đặt bằng lệnh firebase).
- Logic chọn phim là hàm thuần, test bằng Node; phần gửi bọc lại để test giả.
- Quy tắc Firestore: chặn client đọc/ghi `notifications/*`.

### 5. Cài đặt trong app

- Trong bảng tài khoản: mục "Thông báo" với 2 công tắc: "Thông báo phim mới",
  "Nhắc khi phim đã lưu ra rạp". Lưu trên máy (đọc lại khi mở app).
- Cubit cài đặt + interface dịch vụ thông báo để test.

### 6. Chuông thông báo trong app

- Biểu tượng chuông ở thanh trên trang chủ (cạnh nút tìm kiếm / ảnh đại diện).
  Có thông báo chưa xem → chấm đỏ kèm số (quá 9 hiện "9+").
- Bấm chuông → trang "Thông báo": danh sách mới nhất trước, mỗi dòng có tiêu đề,
  nội dung, thời gian tương đối ("Hôm qua", "3 ngày trước"); dòng chưa xem có
  chấm. Mở trang → đánh dấu tất cả đã xem. Bấm dòng có `movieId` → mở trang chi
  tiết phim. Trống → "Chưa có thông báo nào".
- Lưu trên máy, giữ tối đa **50** thông báo gần nhất (cũ hơn bị bỏ).
- Nguồn ghi vào danh sách:
  - Tin đẩy nhận được (app đang mở, app chạy nền, và tin đã mở app khi app tắt).
  - Nhắc phim đã lưu: hệ điều hành không báo lại cho app khi nhắc hiện, nên app
    lưu danh sách nhắc đã hẹn; mỗi lần mở app, nhắc nào đã tới giờ thì chuyển vào
    danh sách thông báo (thời gian = giờ đã hẹn).
- Không ghi trùng: tin đẩy theo mã tin; nhắc theo mã phim + ngày.

### 6b. Tự ghi vào chuông khi dữ liệu đổi (chủ app duyệt 01/12/2026)

- Theo dõi 4 nguồn: phim đang chiếu rạp (hàng "Đang chiếu rạp" trên trang
  chủ, TMDB), phim sắp chiếu (tab Sắp chiếu), phim kinh điển miễn phí
  (`AppConfig.freeClassicIds`), phim Việt miễn phí (`AppVietFilms.films`).
- Sau mỗi lần dữ liệu tải xong (mở app / quay lại app), so với các mã đã thấy
  (lưu trên máy, tối đa 1000 mã mỗi nguồn). Có mã mới → MỘT dòng trong chuông cho
  nguồn đó: tiêu đề "{n} phim mới đang chiếu rạp" / "{n} phim sắp chiếu mới" /
  "Có phim miễn phí mới" / "Có phim Việt miễn phí mới"; nội dung tối đa 3 tên nối
  ", " (+ "…" nếu nhiều hơn; phim miễn phí chưa có tên → "{n} phim"); bấm mở phim
  mới đầu tiên (phim Việt không có mã TMDB thì không mở gì).
- Lần đầu thấy một nguồn: chỉ ghi nhớ, không báo. Chỉ chạy khi "Thông báo phim
  mới" bật. Không theo dõi "Thịnh hành" (đổi mỗi ngày). Chỉ ghi vào chuông, không
  hiện thông báo hệ thống.

### 7. Các quyết định chi tiết (người viết thiết kế tự chọn — chủ app xem lại)

- **Xin quyền (như app thông thường):** lần đầu vào trang chủ sau khi đăng nhập,
  app hỏi quyền thông báo của hệ thống (một lần). Cho phép → cả hai cài đặt bật
  mặc định (đăng ký chủ đề + nhắc phim đã lưu). Từ chối → cả hai tắt, không hỏi
  lại; người dùng bật lại trong cài đặt (khi đó mới hỏi lại / hướng dẫn mở cài
  đặt máy). Hai công tắc độc lập: tắt "Thông báo phim mới" không ảnh hưởng nhắc.
  Android ≤ 12 không có hộp hỏi: coi như đã cho phép.
- **Ngày "ra mắt":** dùng đúng ngày app đang hiện (TMDB `release_date` /
  `first_air_date`, như tab Sắp chiếu) — không gọi thêm API. Vì ngày này có thể là
  ngày ra mắt quốc tế, câu chữ không nói "ra rạp Việt Nam": phim lẻ →
  "{tên} ra mắt hôm nay", phim bộ → "{tên} lên sóng hôm nay". Không tự hẹn lại khi
  ngày ra mắt bị đổi (Danh sách của tôi không lưu lâu dài).
- **"Phim mới" hằng tuần (sửa sau review):** từ `now_playing?region=VN`, phim
  MỚI XUẤT HIỆN trong danh sách (đã ra mắt, chưa từng báo), xếp theo độ phổ
  biến, tối đa 3 — không lọc theo `release_date` vì đó có thể là ngày ra mắt
  quốc tế. Không có → không gửi. Lần chạy đầu chỉ ghi nhớ, không gửi. Tiêu đề "Phim mới đang chiếu
  rạp" (không nói "tuần này"). Chống gửi trùng khi hàm chạy lại: ghi `sentIds`
  TRƯỚC khi gửi (lỡ gửi thiếu một lần còn hơn gửi trùng).
- **Đăng xuất:** thông báo theo MÁY, không theo tài khoản (như đa số app): đăng
  xuất không hủy chủ đề / nhắc; danh sách chuông giữ trên máy. Bấm thông báo khi
  đang ở màn đăng nhập → nhớ phim cần mở, mở sau khi vào trang chủ.
- **Phạm vi nền tảng:** Android + iOS (web/desktop không có Firebase — bỏ qua êm).
- **Deploy:** chỉ hàm mới (`--only functions:weeklyNewReleases`), không đụng các
  hàm chuyển khoản.

## Việc chủ app tự làm

1. Bật gói Blaze cho project Firebase (để deploy hàm hằng tuần).
2. Đặt secret TMDB cho Functions và deploy.
3. Khi có Apple Developer: tạo khóa APNs, tải lên Firebase, bật Push
   Notifications + Background Modes (remote notifications) cho iOS.

## Để người làm quyết

Phiên bản gói, biểu tượng thông báo Android, tên kênh thông báo, chỗ lưu cài đặt
(file nhỏ qua `path_provider` hoặc gói lưu khóa-giá trị), cách sinh mã thông báo
từ `movie.key`, câu chữ phụ.
