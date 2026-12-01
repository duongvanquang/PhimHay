# Thông báo phim mới — Cài đặt cho chủ app

Thiết kế: `docs/superpowers/specs/2026-12-01-new-movie-notifications-design.md`

App có 3 loại thông báo + chuông 🔔 trong app:

| Loại | Chạy ở đâu | Cần gì |
|---|---|---|
| Nhắc phim đã lưu ra mắt (9:00 ngày ra mắt) | Trên máy người dùng | Không cần gì thêm (Android + iPhone) |
| Phim miễn phí mới | Bạn gửi từ Firebase Console | Android: sẵn sàng. iPhone: cần khóa APNs |
| Phim mới đang chiếu rạp (thứ Hai 9:00) | Hàm máy chủ `weeklyNewReleases` | Gói Blaze + secret TMDB. iPhone: cần khóa APNs |

Người dùng bật / tắt trong bảng tài khoản (bấm ảnh đại diện) → mục "Thông báo".

## 1. Gửi "Có phim miễn phí mới" (miễn phí, không cần Blaze)

1. Thêm phim vào app (`lib/common/app_free_classics.dart` hoặc
   `lib/common/app_viet_films.dart`) và phát hành bản cập nhật.
2. Firebase Console → dự án `flutter-2026-f11f5` → **Messaging** → **New campaign**
   → **Notifications**.
3. Tiêu đề, nội dung (vd: "Có phim miễn phí mới" / "Bố Già (Web Drama) đã có
   trong app").
4. **Target** → **Topic** → `free_movies`.
5. (Tùy chọn) **Additional options → Custom data**: `movieId` = mã TMDB của phim
   (bấm thông báo sẽ mở đúng phim), `mediaType` = `movie` hoặc `tv`.
6. Gửi ngay hoặc hẹn giờ.

## 2. Bật thông báo hằng tuần (cần gói Blaze)

1. Firebase Console → **Usage and billing** → nâng lên **Blaze** (trả theo mức
   dùng; bạn tự quyết, vì liên quan thanh toán).
2. Đặt khóa TMDB cho máy chủ (bạn tự gõ khóa khi được hỏi):

   ```bash
   cd functions && firebase functions:secrets:set TMDB_API_KEY --project flutter-2026-f11f5
   ```

3. Chỉ đưa hàm mới lên (không đụng các hàm chuyển khoản):

   ```bash
   cd functions && firebase deploy --only functions:weeklyNewReleases --project flutter-2026-f11f5
   ```

4. Thử ngay (không chờ thứ Hai): Google Cloud Console → **Cloud Scheduler** →
   job của `weeklyNewReleases` → **Force run**. Xem log trong Firebase Console →
   Functions → Logs.

Hàm báo các phim MỚI XUẤT HIỆN trong danh sách đang chiếu rạp ở Việt Nam
(chưa từng báo), tối đa 3 phim; tuần nào không có phim mới thì không gửi. Lần
chạy đầu tiên chỉ ghi nhớ danh sách hiện tại, không gửi. Danh sách phim đã báo nằm ở Firestore
`notifications/newReleases` (app không đọc / ghi được).

## 3. Khi có tài khoản Apple Developer (để iPhone nhận tin đẩy)

1. developer.apple.com → Certificates, Identifiers & Profiles → **Keys** → tạo
   khóa **Apple Push Notifications service (APNs)**, tải file `.p8`, ghi lại
   Key ID và Team ID.
2. Firebase Console → Project settings → **Cloud Messaging** → app iOS →
   **APNs Authentication Key** → tải `.p8` lên + nhập Key ID, Team ID.
3. Xcode → Runner → **Signing & Capabilities** → thêm **Push Notifications** và
   **Background Modes** (tick **Remote notifications**).
4. Build lại app. Chưa làm các bước này thì iPhone vẫn có nhắc phim đã lưu; chỉ
   tin đẩy là chưa tới.

## Thử trên máy

- Nhắc phim đã lưu hiện sau 1 phút thay vì ngày ra mắt:
  `flutter run --dart-define=NOTIF_TEST_SOON=true ...` (chỉ dùng để thử).
- Gửi thử tin đẩy tới máy Android: gửi tới chủ đề `free_movies` như mục 1
  (máy đã bật "Thông báo phim mới" sẽ nhận).
