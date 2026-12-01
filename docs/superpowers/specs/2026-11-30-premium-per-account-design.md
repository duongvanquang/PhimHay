# Gỡ quảng cáo theo tài khoản (Firestore) — thiết kế ngắn

Ngày: 2026-11-30 · Trạng thái: chờ duyệt

## Mục đích
Gói "Gỡ quảng cáo" (mua 1 lần) gắn với **tài khoản đăng nhập** (Firebase `uid`), không gắn với máy.
- Mua bằng tài khoản A → A hết quảng cáo trên mọi máy.
- Tài khoản B đăng nhập cùng máy → vẫn có quảng cáo, kể cả khi bấm "Khôi phục".

## Các cách đã cân nhắc
| | Cách | Kết luận |
|---|---|---|
| **A** | Firestore, app tự ghi sau khi cửa hàng báo mua thành công | **Chọn.** Miễn phí, làm nhanh, đủ cho gói giá thấp |
| B | Firestore + Cloud Functions kiểm tra hóa đơn với Apple/Google | Để sau: cần gói Firebase trả phí + khóa API cửa hàng |
| C | Gắn mã tài khoản vào giao dịch cửa hàng, không máy chủ | Bỏ: iOS có thể không trả mã khi khôi phục |

## Dữ liệu (Firestore)
- `premium/{uid}` — `{ purchaseKey, productId, platform, grantedAt }`. Có tài liệu = đã gỡ quảng cáo.
- `purchases/{purchaseKey}` — `{ uid, productId, platform, createdAt }`. **Một giao dịch chỉ gắn một tài khoản.**
- `purchaseKey` = mã giao dịch ổn định của cửa hàng:
  - iOS (StoreKit 2): `originalId` của giao dịch (khôi phục vẫn ra cùng mã).
  - Android: `purchaseToken`.

## Luồng
1. **Mở app / đăng nhập:** nghe `premium/{uid}`. Firestore lưu đệm trong máy → lần mở sau không nháy quảng cáo.
2. **Đăng xuất:** về trạng thái có quảng cáo.
3. **Mua xong hoặc Khôi phục:** cửa hàng trả `purchaseKey` →
   - `purchases/{key}` chưa có → ghi cùng lúc (batch) `purchases/{key}` + `premium/{uid}`.
   - Đã có và đúng `uid` này → bật Premium.
   - Đã có nhưng của `uid` khác → báo *"Giao dịch này đã gắn với tài khoản khác."*, giữ quảng cáo.
4. **Cửa hàng báo về khi chưa đăng nhập** (giao dịch dở dang lúc mở app) → giữ lại, xử lý ngay khi biết `uid`.

## Quy tắc bảo mật (firestore.rules)
- `premium/{uid}`: chỉ chủ tài khoản đọc; chỉ được **tạo** khi `purchases/{key}` (sau batch) thuộc đúng `uid` đó; không sửa/xóa.
- `purchases/{key}`: người đã đăng nhập được `get` (để phát hiện trùng); chỉ tạo với `uid` của mình; không `list`, không sửa/xóa.

## Thay đổi trong code
- Bỏ `PremiumCache` (cờ theo máy). File `premium.flag` cũ bị bỏ qua.
- Thêm `PremiumRepository` (giao diện) + bản Firestore + bản giả cho test.
- `PremiumStore` trả về sự kiện kèm `purchaseKey` thay vì chỉ trạng thái.
- `PremiumCubit` nghe `AuthCubit` để đổi tài khoản.
- Thêm thư viện `cloud_firestore`, `in_app_purchase_storekit` (đọc `originalId`).

## Không làm (lần này)
- Kiểm tra hóa đơn ở máy chủ (cách B).
- Thu hồi Premium khi người dùng được hoàn tiền.

## Rủi ro chấp nhận
- Người rành kỹ thuật có thể tự ghi Firestore để có Premium mà không trả tiền.

## Cần làm trên Firebase
- Bật Cloud Firestore cho project `flutter-2026-f11f5`, vị trí **asia-southeast1 (Singapore)**, chế độ production. Vị trí **không đổi được** sau khi tạo.
- Triển khai `firestore.rules` bằng Firebase CLI.

## Kiểm tra
- Test Cubit: đăng nhập/đăng xuất đổi trạng thái; mua → ghi; giao dịch của tài khoản khác → báo lỗi; sự kiện đến trước khi đăng nhập.
- Test quy tắc bảo mật: chưa có (cần Firestore emulator) → ghi chú lại.
- Chạy thử trên simulator iOS với StoreKit: mua bằng A, đăng nhập B → còn quảng cáo.
