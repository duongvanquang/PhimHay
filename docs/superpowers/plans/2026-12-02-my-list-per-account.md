# Lưu "Danh sách của tôi" theo tài khoản — kế hoạch

> Thực hiện: superpowers:executing-plans (làm ngay trong phiên). Commit chỉ khi
> người dùng bảo.

**Goal:** Danh sách phim đã lưu nằm trên Firestore theo tài khoản; nhắc ra mắt
đi theo tài khoản.

**Spec:** `docs/superpowers/specs/2026-12-02-my-list-per-account-design.md`

## Global Constraints

- `material_ui` (không dùng flutter/material), Cubit + equatable, chuỗi trong
  `AppStrings`, tham số riêng tư dạng `this._x`.
- Đường dẫn: `users/{uid}/myList/{Movie.key}`; `savedAt` là giờ máy.
- Không commit / push khi chưa được bảo.

## Review Focus

1. Đổi tài khoản giữa chừng: bản Firestore của tài khoản cũ tới muộn không được
   ghi đè danh sách tài khoản mới.
2. Đăng xuất: nhắc của tài khoản cũ bị hủy kể cả khi trang chủ đã đóng.
3. Firestore bắn 2 bản liền nhau → danh sách nhắc chờ (`notif_pending_reminders`)
   không mất mục nào.
4. Ghi lỗi (quy tắc chưa deploy / bị chặn) → giao diện trả lại như cũ, có báo.
5. Dữ liệu lạ trên Firestore (thiếu trường, sai kiểu) → bỏ phim đó, không crash.

---

### Task 1: Kho lưu + chuyển đổi Movie ↔ Firestore

**Files:** Create `lib/services/my_list_repository.dart`,
`test/fakes/fake_my_list_repository.dart`, `test/my_list_repository_test.dart`.

**Produces:**
- `abstract interface class MyListRepository { Stream<List<Movie>> watch(String uid); Future<void> save(String uid, Movie movie, DateTime savedAt); Future<void> remove(String uid, String key); }`
- `class MyListSaveException implements Exception`
- `FirestoreMyListRepository({FirebaseFirestore? firestore})` với
  `static Map<String, Object?> toData(Movie, DateTime savedAt)` và
  `static Movie? fromData(Map<String, Object?>)` (null khi dữ liệu hỏng).
- `FakeMyListRepository`: lưu theo uid, `failNext`, `emit` khi đổi, `seed`.

Tests: round trip giữ đủ trường (ngày ra mắt chỉ ngày, phim bộ); dữ liệu hỏng
→ null; thiếu trường tùy chọn → ok.

### Task 2: `MyListCubit` theo tài khoản

**Files:** Modify `lib/blocs/my_list/my_list_cubit.dart`,
`test/blocs/my_list_and_rating_test.dart` → tách
`test/blocs/my_list_cubit_test.dart`.

**Produces:** `MyListCubit({required MyListRepository repository, required Stream<String?> userIds, String? initialUserId, DateTime Function()? clock})`, `void init()`,
`bool contains(Movie)`, `Future<bool> toggle(Movie)`.

Tests: tải danh sách tài khoản; đăng xuất → rỗng; đổi tài khoản → rỗng rồi
danh sách mới, bản cũ tới muộn bị bỏ; toggle ghi vào kho + đổi ngay; ghi lỗi →
trả danh sách máy chủ, trả false; chưa đăng nhập → toggle trả false.

### Task 3: Nhắc đi theo tài khoản

**Files:** Modify `lib/services/notification_coordinator.dart`,
`lib/pages/main_page.dart`, `lib/app.dart`, `test/helpers/test_app.dart`,
`test/notification_coordinator_test.dart`.

**Produces:** `NotificationCoordinator({..., Stream<List<Movie>>? savedLists, List<Movie> initialSaved = const []})`;
`onMyListChanged` chạy lần lượt.

Tests: danh sách về rỗng (đăng xuất) → hủy nhắc; 2 lần đổi liền nhau → cả hai
nhắc còn trong danh sách chờ.

### Task 4: Báo lỗi khi không lưu được

**Files:** Modify `lib/widgets/movie_action_row.dart`, `lib/pages/home_page.dart`,
`lib/common/app_strings.dart`; test trong `test/widget_test.dart`.

Test: kho lỗi → bấm lưu → hiện `AppStrings.myListSaveFailed`, nút về "chưa lưu".

### Task 5: Quy tắc Firestore

**Files:** Modify `firestore.rules`, `functions/test/rules.js`.

Tests (emulator): chủ đọc/ghi/xóa được; người khác bị chặn; khóa sai mẫu, khóa
không khớp id, trường lạ, sai kiểu → 403.

### Task 6: Mở lại app vẫn còn danh sách

Test widget: lưu phim → dựng lại app với cùng kho → "Danh sách của tôi" còn phim.
