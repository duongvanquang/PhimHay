# Thông báo phim mới — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Người dùng nhận thông báo khi phim đã lưu ra mắt, khi có phim miễn phí mới và phim mới ra rạp hằng tuần, có chuông 🔔 + danh sách thông báo trong app.

**Architecture:** Logic thuần (lập lịch nhắc, hộp thư, cài đặt, điều phối) nằm trong Cubit / lớp Dart test được bằng `FakeNotificationService`. Một `NotificationService` thật bọc `firebase_messaging` (chủ đề) + `flutter_local_notifications` (nhắc hẹn giờ, hiện tin khi app đang mở). Hàm máy chủ `weeklyNewReleases` (Cloud Functions v2, lịch thứ Hai 09:00) chọn phim bằng hàm thuần trong `functions/notify.js`.

**Tech Stack:** Flutter 3.50 / Dart 3.14, `material_ui`, flutter_bloc; `firebase_messaging` 17.1.0, `flutter_local_notifications` 23.0.4, `timezone` 0.11.2, `flutter_timezone` 5.1.1, `shared_preferences` 2.5.6; Node 22, firebase-functions 6.6.0, firebase-admin 13.10.0.

**Spec:** `docs/superpowers/specs/2026-12-01-new-movie-notifications-design.md`

## Global Constraints

- Chuỗi hiển thị trong `AppStrings`, hằng số trong `AppConfig`, kích thước trong `AppSizes`; dùng `package:material_ui/material_ui.dart`.
- Chủ đề FCM: `free_movies`, `new_releases`.
- Nhắc phim đã lưu: **09:00 giờ máy** ngày ra mắt; chỉ khi ngày ra mắt **sau hôm nay**.
- Câu chữ nhắc: phim lẻ "{tên} ra mắt hôm nay"; phim bộ "{tên} lên sóng hôm nay"; tiêu đề "Phim đã lưu ra mắt".
- Hộp thư: tối đa **50** thông báo, mới nhất trước; chấm đỏ đếm chưa xem, quá 9 → "9+".
- Hàm tuần: `onSchedule` thứ Hai 09:00 `Asia/Ho_Chi_Minh`; `now_playing?region=VN&language=vi-VN`; ra mắt trong **14 ngày**; chưa báo; theo độ phổ biến; tối đa **3**; ghi `notifications/newReleases.sentIds` TRƯỚC khi gửi; tiêu đề "Phim mới đang chiếu rạp".
- Xin quyền một lần ở lần đầu vào trang chủ; cho phép → cả 2 cài đặt bật; từ chối → cả 2 tắt, không tự hỏi lại.
- Thông báo theo máy (đăng xuất không hủy); bấm thông báo khi chưa vào trang chủ → mở sau khi vào.
- iOS chưa có APNs: không đăng ký chủ đề, không báo lỗi. Web/desktop: bỏ qua êm.
- Không commit (chủ app chưa yêu cầu); không deploy (chủ app tự làm).

## Review Focus

- Người dùng từ chối quyền → không hẹn nhắc, không đăng ký chủ đề, không hỏi lại mỗi lần mở app (Task 3).
- Lưu phim ra mắt HÔM NAY hoặc không có ngày → không hẹn nhắc (Task 2).
- Cùng một tin đẩy tới hai lần (đang mở + bấm mở) → hộp thư chỉ có một dòng (Task 1).
- Hộp thư quá 50 → bỏ cái cũ nhất, không phình mãi (Task 1).
- Bấm thông báo khi đang ở màn đăng nhập → mở đúng phim sau khi vào trang chủ (Task 4).

---

### Task 1: Thư viện + mô hình thông báo + hộp thư

**Files:**
- Modify: `pubspec.yaml` (thêm 5 gói ở Tech Stack)
- Create: `lib/models/app_notification.dart`, `lib/blocs/notifications/notification_inbox_cubit.dart`
- Modify: `lib/common/app_config.dart` (`notificationInboxLimit = 50`, `topicFreeMovies`, `topicNewReleases`)
- Test: `test/blocs/notification_inbox_cubit_test.dart`

**Interfaces:**
- Produces: `class AppNotification extends Equatable { String id; String title; String body; DateTime at; int? movieId; MediaType mediaType; bool read; Map<String,Object?> toJson(); factory fromJson(Map) }`
- Produces: `class NotificationInboxCubit extends Cubit<List<AppNotification>> { Future<void> load(); Future<void> add(AppNotification n); Future<void> markAllRead(); int get unreadCount; static Future<void> appendInBackground(AppNotification n) }` — lưu `SharedPreferences` khóa `notification_inbox` (JSON list).

- [ ] **Step 1: Test** (`SharedPreferences.setMockInitialValues({})` trong `setUp`):
  - `add` đặt mới nhất lên đầu; `unreadCount` = số chưa đọc.
  - `add` cùng `id` hai lần → 1 dòng.
  - Thêm 51 cái → còn 50, cái cũ nhất bị bỏ.
  - `markAllRead` → `unreadCount == 0`; `load` trên cubit mới đọc lại đúng danh sách (lưu bền).
  - `appendInBackground` rồi `load` → thấy thông báo.
- [ ] **Step 2:** `flutter test test/blocs/notification_inbox_cubit_test.dart` → FAIL (chưa có file).
- [ ] **Step 3:** `flutter pub add firebase_messaging:17.1.0 flutter_local_notifications:23.0.4 timezone:0.11.2 flutter_timezone:5.1.1 shared_preferences:2.5.6`, viết model + cubit.
- [ ] **Step 4:** test → PASS; `flutter analyze` sạch.

### Task 2: Lập lịch nhắc phim đã lưu (thuần)

**Files:**
- Create: `lib/models/release_reminder.dart`, `lib/services/release_reminders.dart`
- Modify: `lib/common/app_strings.dart` (`reminderTitle`, `reminderMovieBody(t)`, `reminderTvBody(t)`), `lib/common/app_config.dart` (`reminderHour = 9`)
- Test: `test/release_reminders_test.dart`

**Interfaces:**
- Produces: `class ReleaseReminder extends Equatable { int id; String title; String body; DateTime at; int movieId; MediaType mediaType; toJson/fromJson; AppNotification toNotification() }` (id thông báo = `'reminder-$id-${at.toIso8601String().substring(0,10)}'`).
- Produces: `class ReleaseReminders { static int idFor(Movie m) /* tv: 1000000000 + id; movie: id */; static ReleaseReminder? plan(Movie m, DateTime now); static ({List<ReleaseReminder> schedule, List<int> cancel}) diff(List<Movie> before, List<Movie> after, DateTime now); static List<ReleaseReminder> due(List<ReleaseReminder> pending, DateTime now) }`

- [ ] **Step 1: Test:**
  - Phim ra mắt 10/12/2026, now 01/12/2026 10:00 → `at == DateTime(2026,12,10,9)`, body "{tên} ra mắt hôm nay".
  - Phim bộ → body "lên sóng hôm nay"; `idFor` phim bộ ≠ phim lẻ cùng số.
  - Ra mắt hôm nay / hôm qua / không có ngày → `plan == null`.
  - `diff`: thêm phim sắp ra → schedule 1; bỏ phim → cancel đúng `idFor`; phim đã ra → không schedule.
  - `due`: chỉ trả nhắc có `at <= now`.
- [ ] **Step 2:** FAIL. **Step 3:** viết. **Step 4:** PASS.

### Task 3: Dịch vụ thông báo (interface + bản giả) + cài đặt

**Files:**
- Create: `lib/services/notification_service.dart` (interface + `NotificationTarget`), `lib/models/notification_settings.dart`, `lib/blocs/notifications/notification_settings_cubit.dart`, `test/fakes/fake_notification_service.dart`
- Test: `test/blocs/notification_settings_cubit_test.dart`

**Interfaces:**
- Produces: `abstract class NotificationService { Future<bool> requestPermission(); Future<void> setTopicsEnabled(bool on); Future<void> schedule(ReleaseReminder r); Future<void> cancel(int id); Future<void> cancelAll(); Future<void> show(AppNotification n); Stream<AppNotification> get received; Stream<NotificationTarget> get opened; Future<NotificationTarget?> initialTarget(); }`
- Produces: `class NotificationTarget extends Equatable { int movieId; MediaType mediaType; }`
- Produces: `class NotificationSettings extends Equatable { bool newMovies; bool savedReminders; bool asked; }`; `NotificationSettingsCubit(NotificationService)` với `Future<void> init()`, `Future<void> setNewMovies(bool)`, `Future<void> setSavedReminders(bool)`. Lưu `SharedPreferences` (`notif_new_movies`, `notif_reminders`, `notif_asked`).
- Produces (fake): `FakeNotificationService { bool grant; int permissionAsks; bool? topicsEnabled; List<ReleaseReminder> scheduled; List<int> cancelled; List<AppNotification> shown; void emitReceived(AppNotification); void emitOpened(NotificationTarget); NotificationTarget? initial; }`

- [ ] **Step 1: Test:**
  - Lần đầu `init`, cho phép → hỏi 1 lần; cả 2 bật; `topicsEnabled == true`.
  - Lần đầu từ chối → cả 2 tắt; `topicsEnabled` không bật; `init` lần sau (cubit mới) → `permissionAsks` vẫn 1.
  - `setNewMovies(false)` → `topicsEnabled == false`, nhắc vẫn bật.
  - `setSavedReminders(false)` → `cancelAll` được gọi.
  - Đang tắt do từ chối, `setNewMovies(true)` → hỏi quyền lại; cho phép → bật.
- [ ] **Step 2:** FAIL. **Step 3:** viết. **Step 4:** PASS.

### Task 4: Điều phối (nhắc theo Danh sách của tôi, tin đẩy, bấm thông báo)

**Files:**
- Create: `lib/services/notification_coordinator.dart`
- Test: `test/notification_coordinator_test.dart`

**Interfaces:**
- Consumes: Task 1–3.
- Produces: `class NotificationCoordinator { NotificationCoordinator({required NotificationService service, required NotificationInboxCubit inbox, required NotificationSettingsCubit settings, DateTime Function()? clock}); Future<void> start(); Future<void> onMyListChanged(List<Movie> before, List<Movie> after); void attachOpener(void Function(NotificationTarget) open); void detachOpener(); Future<void> dispose(); }` — lưu nhắc đã hẹn (`SharedPreferences` `notif_pending_reminders`), `start()` chuyển nhắc tới giờ vào hộp thư, nghe `received` → `inbox.add` + `service.show`, nghe `opened`/`initialTarget` → gọi opener (chưa có opener → giữ chờ, gọi khi `attachOpener`).

- [ ] **Step 1: Test:**
  - Nhắc bật, thêm phim sắp ra → `scheduled` có 1; bỏ → `cancelled` có `idFor`.
  - Nhắc tắt → thêm phim không hẹn.
  - Nhắc đã hẹn tới giờ (clock sau `at`) → `start` thêm vào hộp thư đúng 1 lần (gọi `start` 2 lần vẫn 1).
  - `emitReceived` → hộp thư +1 và `shown` +1.
  - `emitOpened` trước khi `attachOpener` → opener nhận target sau khi attach; sau attach → nhận ngay.
- [ ] **Step 2:** FAIL. **Step 3:** viết. **Step 4:** PASS.

### Task 5: Giao diện: chuông, trang Thông báo, cài đặt

**Files:**
- Create: `lib/widgets/notification_bell.dart`, `lib/pages/notifications_page.dart`, `lib/widgets/notification_settings_section.dart`
- Modify: `lib/widgets/home_app_bar.dart` (chuông trước nút tìm kiếm), `lib/widgets/account_sheet.dart` (mục cài đặt sau `PremiumSection`), `lib/common/app_strings.dart`
- Test: `test/notifications_ui_test.dart`

**Interfaces:**
- Consumes: `NotificationInboxCubit`, `NotificationSettingsCubit`.
- Produces: `NotificationsPage.open(context)`; dòng có `movieId` → `MovieDetailPage.open(context, Movie(id,...,mediaType), 'notif-$id')`.
- Copy: "Thông báo", "Chưa có thông báo nào", "Thông báo phim mới", "Nhắc khi phim đã lưu ra mắt"; thời gian: "Vừa xong", "{n} phút trước", "{n} giờ trước", "Hôm qua", "{n} ngày trước".

- [ ] **Step 1: Test:** 3 chưa đọc → chuông hiện "3"; 12 → "9+"; 0 → không chấm. Bấm chuông → trang Thông báo, mở trang → `unreadCount == 0`. Trống → "Chưa có thông báo nào". Công tắc "Thông báo phim mới" tắt → fake `topicsEnabled == false`. Hàm thời gian tương đối trả đúng chuỗi.
- [ ] **Step 2:** FAIL. **Step 3:** viết. **Step 4:** PASS; sửa test cũ bị ảnh hưởng (testApp cung cấp fake + 2 cubit).

### Task 6: Dịch vụ thật + nối vào app + cấu hình nền tảng

**Files:**
- Create: `lib/services/firebase_notification_service.dart`
- Modify: `lib/main.dart` (khởi tạo; `FirebaseMessaging.onBackgroundMessage` → `NotificationInboxCubit.appendInBackground`), `lib/app.dart` (providers, `navigatorKey`, tham số `notificationService`), `lib/pages/main_page.dart` (gọi `settings.init()` lần đầu, `BlocListener<MyListCubit>` → `onMyListChanged`, `attachOpener` mở chi tiết), `android/app/src/main/AndroidManifest.xml` (POST_NOTIFICATIONS, receivers theo README flutter_local_notifications, default channel), `ios/Runner/AppDelegate.swift` (delegate UNUserNotificationCenter theo README), `test/helpers/test_app.dart`, `widget_test.dart` (MyApp nhận fake)
- Verify: build iOS simulator + Android debug; thử nhắc (đặt giờ gần để xem hiện).

**Interfaces:**
- Produces: `class FirebaseNotificationService implements NotificationService` — `tz` + `flutter_timezone` cho múi giờ máy; Android channel `new_movies` "Phim mới"; iOS bỏ qua chủ đề khi `getAPNSToken()` null; web/desktop: mọi hàm no-op.

- [ ] **Step 1:** Viết dịch vụ thật (đọc API thật của gói trong `~/.pub-cache` trước, không đoán chữ ký).
- [ ] **Step 2:** Nối app; `flutter analyze` sạch; `flutter test` toàn bộ PASS.
- [ ] **Step 3:** Build iOS simulator, mở app: hộp xin quyền hiện; chuông hiện; lưu phim → (tạm) hẹn sau 1 phút ở build debug bằng cờ `--dart-define=NOTIF_TEST_SOON=true` → thông báo hiện → vào app thấy trong chuông.

### Task 7: Hàm máy chủ hằng tuần + hướng dẫn

**Files:**
- Create: `functions/notify.js`, `functions/test/notify.test.js`, `docs/notifications_setup.md`
- Modify: `functions/index.js` (export `weeklyNewReleases`), `functions/package.json` (test chạy cả notify), `firestore.rules` (ghi chú `notifications/*` chỉ máy chủ)

**Interfaces:**
- Produces: `pickNewReleases(results, sentIds, now) → [{id,title}]` (lọc ra mắt trong 14 ngày tính theo `release_date`, bỏ `sentIds`, sắp `popularity` giảm, tối đa 3); `buildMessage(picked) → {topic:'new_releases', notification:{title,body}, data:{movieId,mediaType:'movie'}}`.

- [ ] **Step 1: Test** (`node --test`): bỏ phim đã báo; bỏ phim cũ hơn 14 ngày; xếp theo popularity; tối đa 3; rỗng → `[]`; `buildMessage` body nối tên bằng ", " và `movieId` là phim đầu.
- [ ] **Step 2:** FAIL. **Step 3:** viết `notify.js` + export trong `index.js` (secret `TMDB_API_KEY`; đọc `sentIds`, chọn, ghi `sentIds` (giữ 200 gần nhất) TRƯỚC khi `getMessaging().send`). **Step 4:** `npm test` PASS.
- [ ] **Step 5:** `docs/notifications_setup.md`: bật Blaze; `firebase functions:secrets:set TMDB_API_KEY`; `firebase deploy --only functions:weeklyNewReleases`; gửi phim miễn phí mới từ Console (chủ đề `free_movies`, dữ liệu `movieId`); khi có Apple Developer: khóa APNs + Push capability + Background Modes.

### Task 8: Tự ghi vào chuông khi dữ liệu đổi (spec §6b)

**Files:**
- Create: `lib/services/content_watcher.dart`, `test/content_watcher_test.dart`
- Modify: `lib/pages/main_page.dart` (BlocListener HomeCubit / ComingSoonCubit; kiểm tra danh sách miễn phí + phim Việt khi bắt đầu), `lib/app.dart` + `test/helpers/test_app.dart` (provider), `lib/common/app_strings.dart`

**Interfaces:**
- Produces: `enum WatchedSource { nowPlaying, comingSoon, freeClassics, vietFilms }`; `class WatchedItem { String id; String? title; int? movieId; MediaType mediaType }`; `class ContentWatcher { ContentWatcher({required NotificationInboxCubit inbox, required NotificationSettingsCubit settings, DateTime Function()? clock}); Future<void> check(WatchedSource source, List<WatchedItem> items); }` — SharedPreferences `watch_<source>`.

- [ ] **Step 1: Test:** lần đầu → không ghi, lần sau có mã mới → 1 dòng đúng tiêu đề / nội dung / movieId; không có mã mới → không ghi; "Thông báo phim mới" tắt → không ghi; 5 tên → 3 tên + "…"; phim không có tên → "{n} phim"; danh sách rỗng (lỗi tải) → không ghi đè.
- [ ] **Step 2:** FAIL. **Step 3:** viết. **Step 4:** PASS. **Step 5:** nối vào MainPage + test tích hợp (HomeCubit tải xong → watcher được gọi).
