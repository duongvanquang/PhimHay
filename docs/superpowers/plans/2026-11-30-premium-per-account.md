# Gỡ quảng cáo theo tài khoản — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Gói "Gỡ quảng cáo" gắn với Firebase `uid` qua Firestore thay vì cờ theo máy.

**Architecture:** `PremiumStore` (cửa hàng) trả sự kiện kèm `purchaseKey`. `PremiumRepository` (Firestore) ghi/đọc quyền theo `uid` và chặn một giao dịch dùng cho hai tài khoản. `PremiumCubit` nghe luồng `uid` từ `AuthCubit`, nghe quyền của `uid` hiện tại, và nhận giao dịch từ cửa hàng.

**Tech Stack:** Flutter 3.50, flutter_bloc, in_app_purchase 3.3.1 (+ in_app_purchase_storekit để đọc `originalId`), cloud_firestore, Firebase CLI 15.37.

**Spec:** `docs/superpowers/specs/2026-11-30-premium-per-account-design.md`

## Global Constraints
- Firestore project `flutter-2026-f11f5`, database `(default)`, location `asia-southeast1` (đã tạo).
- Collections: `premium/{uid}` `{purchaseKey, productId, platform, grantedAt}`; `purchases/{purchaseKey}` `{uid, productId, platform, createdAt}`.
- `purchaseKey`: iOS = `ios_<SK2 originalId>` (SK1 fallback: `ios_<originalTransaction.transactionIdentifier ?? purchaseID>`); Android = `android_<purchaseToken>`; ký tự `/` thay bằng `_`.
- Chữ hiển thị nằm trong `AppStrings`; chú thích code tiếng Việt như phần còn lại của project.
- Không còn `PremiumCache` / `premium.flag`.

## Review Focus
1. Giao dịch cửa hàng gửi lại lúc mở app **trước khi** biết `uid` → phải được ghi cho tài khoản khi `uid` có (Task 3 test `pending event claimed after login`).
2. Đăng xuất (uid → null) → hiện lại quảng cáo **và** bỏ giao dịch đang chờ, để tài khoản đăng nhập sau không nhận nhầm (Task 3 test `sign-out drops pending event`).
3. Tài khoản B (cùng Apple ID) bấm Khôi phục giao dịch của A → báo "đã gắn với tài khoản khác", giữ quảng cáo (Task 3 test `restore of another account's purchase`).
4. Firestore lỗi/mất mạng khi ghi → báo lưu thất bại, không bật Premium giả (Task 3 test `claim failure`).
5. Đổi tài khoản A → B khi A đang Premium → B thấy quảng cáo (hủy nghe `premium/A`) (Task 3 test `switch account`).

---

### Task 1: Sự kiện cửa hàng kèm `purchaseKey`

**Files:**
- Modify: `lib/services/premium_store.dart`, `pubspec.yaml` (thêm `in_app_purchase_storekit`)
- Modify: `test/fakes/fake_premium_store.dart`

**Interfaces:**
- Produces:
  - `class PurchaseEvent { const PurchaseEvent(this.outcome, {this.purchaseKey, this.productId, this.platform}); final PurchaseOutcome outcome; final String? purchaseKey; final String? productId; final String? platform; }`
  - `PremiumStore.events` → `Stream<PurchaseEvent>` (đổi tên từ `outcomes`).
  - `FakePremiumStore.send(PurchaseOutcome outcome, {String purchaseKey = 'ios_1'})`; `restoreOutcome` gửi kèm `restoreKey` (mặc định `'ios_1'`).

- [ ] Step 1: `flutter pub add in_app_purchase_storekit` (cùng bản đã có trong pubspec.lock).
- [ ] Step 2: Thêm `PurchaseEvent`; `InAppPurchaseStore._onPurchases` tạo `purchaseKey` theo Global Constraints (`SK2PurchaseDetails.sk2Transaction?.originalId`, `AppStorePurchaseDetails.skPaymentTransaction.originalTransaction?.transactionIdentifier`, Android `verificationData.serverVerificationData`), `platform` = `'ios'|'android'|'macos'`.
- [ ] Step 3: Cập nhật fake. Chạy `flutter analyze` → chỉ còn lỗi ở `premium_cubit.dart` (sửa ở Task 3).

### Task 2: `PremiumRepository` (Firestore)

**Files:**
- Create: `lib/services/premium_repository.dart`, `test/fakes/fake_premium_repository.dart`
- Modify: `pubspec.yaml` (thêm `cloud_firestore`)

**Interfaces:**
- Produces:
  - `enum ClaimResult { granted, ownedByOther }`
  - `abstract interface class PremiumRepository { Stream<bool> watch(String uid); Future<ClaimResult> claim({required String uid, required String purchaseKey, required String productId, required String platform}); }` — `claim` ném `PremiumSaveException` khi không ghi được.
  - `class FirestorePremiumRepository implements PremiumRepository` — `claim` dùng `runTransaction`: đọc `purchases/{key}`; có và khác `uid` → `ownedByOther`; chưa có → `set` cả `purchases/{key}` và `premium/{uid}` (`FieldValue.serverTimestamp()`); có và đúng `uid` mà thiếu `premium/{uid}` → tạo `premium/{uid}`. `watch` = `snapshots().map((d) => d.exists)`.
  - `FakePremiumRepository` giữ map trong bộ nhớ, có `bool failNextClaim`.

- [ ] Step 1: `flutter pub add cloud_firestore`.
- [ ] Step 2: Viết interface + bản Firestore + bản giả (logic giống nhau, test ở Task 3 qua bản giả).

### Task 3: `PremiumCubit` theo tài khoản

**Files:**
- Modify: `lib/blocs/premium/premium_cubit.dart`, `lib/common/app_strings.dart`
- Delete: `lib/services/premium_cache.dart`
- Test: `test/blocs/premium_cubit_test.dart` (viết lại)

**Interfaces:**
- Consumes: Task 1 `PremiumStore.events`, Task 2 `PremiumRepository`.
- Produces: `PremiumCubit({required PremiumStore store, required PremiumRepository repository, required Stream<String?> userIds, String? initialUserId})`; `init()`, `buy()`, `restore()` giữ nguyên tên. `PremiumState` giữ nguyên.
- New strings: `purchaseOwnedByOther = 'Giao dịch này đã gắn với tài khoản khác.'`, `purchaseSaveFailed = 'Đã thanh toán nhưng chưa lưu được vào tài khoản. Kiểm tra mạng rồi bấm "Khôi phục giao dịch đã mua".'`, `loginToBuy = 'Đăng nhập để mua gói gỡ quảng cáo.'`

- [ ] Step 1: Viết test (bản giả store + repository, `StreamController<String?>` cho uid):
  - `logged in, has premium doc → premium`; `logged in, no doc → free with price`
  - `buy → purchased → claim granted → premium + purchaseSuccess`, repository có `premium/u1`
  - `switch account`: u1 premium → userIds.add('u2') → free
  - `sign out → free`
  - `restore of another account's purchase`: key thuộc u1, đang u2 → free + `purchaseOwnedByOther`
  - `claim failure`: `failNextClaim` → free + `purchaseSaveFailed`
  - `pending event claimed after login`: initialUserId null, store gửi purchased, rồi userIds.add('u1') → premium
  - `sign-out drops pending event`: u1 → null, store gửi purchased, rồi 'u2' → u2 vẫn free, repository không có `premium/u2`
  - `buy while logged out → loginToBuy`
  - giữ các test cũ: chưa có sản phẩm → `storeUnavailable`; mất mạng lúc mở → lấy lại giá; canceled/failed/pending; restore không có gì → `restoreChecked`.
- [ ] Step 2: `flutter test test/blocs/premium_cubit_test.dart` → FAIL (constructor mới).
- [ ] Step 3: Viết lại cubit; xóa `premium_cache.dart`.
- [ ] Step 4: Test cubit PASS.

### Task 4: Nối vào app + test widget

**Files:**
- Modify: `lib/app.dart` (thay `premiumCache` bằng `premiumRepository`; `PremiumCubit(... userIds: authCubit.stream.map((s) => s.user?.uid).distinct(), initialUserId: authCubit.state.user?.uid)`), `test/helpers/test_app.dart`, `test/widget_test.dart`, `test/account_sheet_test.dart`

- [ ] Step 1: Sửa wiring; test helper dùng `FakePremiumRepository` và `initialUserId: 'test-user'`.
- [ ] Step 2: `flutter analyze` sạch, `flutter test` PASS toàn bộ.

### Task 5: Quy tắc bảo mật Firestore

**Files:**
- Create: `firestore.rules`
- Modify: `firebase.json` (thêm `"firestore": {"rules": "firestore.rules"}`)

- [ ] Step 1: Viết rules:
  - `premium/{uid}`: `allow get: if request.auth.uid == uid;` `allow create: if request.auth.uid == uid && getAfter(/databases/$(database)/documents/purchases/$(request.resource.data.purchaseKey)).data.uid == uid;` không update/delete/list.
  - `purchases/{key}`: `allow get: if request.auth != null;` `allow create: if request.auth.uid == request.resource.data.uid;` không update/delete/list.
- [ ] Step 2: `firebase deploy --only firestore:rules --project flutter-2026-f11f5` → "Deploy complete!".

### Task 6: Kiểm tra trên simulator iOS
- [ ] Build + chạy từ Xcode (StoreKit). Tài khoản A mua → hết quảng cáo; Firestore console có `premium/{uidA}` và `purchases/ios_...`.
- [ ] Đăng xuất, đăng nhập B → có quảng cáo; B bấm Khôi phục → "đã gắn với tài khoản khác". (Cần bạn đăng nhập các tài khoản Google.)
