# Gỡ quảng cáo bằng chuyển khoản VietQR (ngoài store) — thiết kế ngắn

Ngày: 2026-11-30 · Trạng thái: chờ duyệt · Làm theo mẫu Lumora (`~/Desktop/lumora`)

## Mục đích
Bán gói "Gỡ quảng cáo" (49.000 ₫, mua 1 lần, theo tài khoản) bằng **chuyển khoản ngân hàng qua mã VietQR**,
cho bản **APK cài ngoài / web**. Bản App Store / Google Play giữ thanh toán của Apple / Google như hiện tại.

## Các cách đã cân nhắc
| | Cách | Kết luận |
|---|---|---|
| **A** | VietQR chỉ bật bằng cờ build `PHIMHAY_BANK=true`; bản store giữ Apple/Google | **Chọn** (như Lumora) |
| B | Chỉ VietQR, bỏ Apple/Google | Bỏ: không đưa được lên store |

## Luồng
1. Người dùng (đã đăng nhập) bấm **"Gỡ quảng cáo – 49.000 ₫ (chuyển khoản)"**.
2. App gọi Cloud Function `bankOrderCreate` → server tạo/dùng lại đơn `orders/{mã}` (hạn 30 phút) và trả
   mã đơn, số tiền, thông tin ngân hàng nhận.
3. App hiện **trang chuyển khoản**: mã VietQR (tạo trên máy, chuẩn NAPAS), số tiền, nội dung chuyển khoản = mã đơn,
   ngân hàng / số tài khoản / chủ tài khoản (có nút chép), đồng hồ hết hạn.
4. Người dùng quét QR bằng app ngân hàng và chuyển.
5. **SePay** thấy tiền vào → gọi `bankWebhook` (khóa API) → server tìm mã đơn trong nội dung, đủ tiền thì:
   đơn = `paid`, ghi `purchases/bank_{mã}` + `premium/{uid}` (cùng chỗ với gói mua qua store).
6. App đang nghe `premium/{uid}` (đã có) → tự chuyển sang "Bạn đã gỡ quảng cáo", đóng trang chuyển khoản.

## Server (`functions/`, Node 22, firebase-functions v2, vùng asia-southeast1)
- `bank.js` (không đụng Firebase, có test `node --test`): `makeCode` (`PHM` + 8 ký tự, bỏ 0/O/1/I),
  `findCodes` (chịu được ngân hàng chèn chữ / đổi hoa thường), `createOrder`, `sameKey` (so khóa an toàn), `settle`.
- `bankOrderCreate` (onCall, cần đăng nhập): dùng lại đơn còn hạn; tối đa 10 đơn chờ / người.
  Từ chối nếu tài khoản đã gỡ quảng cáo.
- `bankWebhook` (onRequest, secret `SEPAY_API_KEY`): chỉ nhận "tiền vào" đúng số tài khoản; mỗi giao dịch ngân hàng
  xử lý **một lần** (`processed/{sha256}`); thiếu tiền / nhận tiền lần hai / tài khoản đã gỡ rồi → ghi log để **hoàn tiền tay**.
- Thông tin ngân hàng trong `functions/.env` (không đưa lên Git) — **bạn tự điền**.

## App
- Cờ `PHIMHAY_BANK` (mặc định tắt). Bật → nút mua đi theo luồng chuyển khoản thay vì Apple/Google.
- Thêm `qr_flutter`, `cloud_functions`. `lib/services/vietqr.dart` (chép từ Lumora, có test CRC).
- `BankCheckoutPage` + `BankCheckoutCubit` (tạo đơn, đếm ngược, hết hạn → nút tạo đơn mới).
- Quy tắc Firestore: `orders`, `processed` chỉ server đọc/ghi.

## Không làm (lần này)
- Trang quản lý đơn / hoàn tiền trong app (Lumora có `admin_orders`). Hoàn tiền tay theo log.
- App Check.

## Bạn phải tự làm trước khi dùng thật
1. Nâng Firebase project `flutter-2026-f11f5` lên **Blaze** (gắn thẻ, đặt cảnh báo ngân sách).
2. Đăng ký **SePay**, liên kết tài khoản ngân hàng nhận tiền.
3. Điền `functions/.env` (BIN, số tài khoản, tên ngân hàng, chủ tài khoản) và đặt secret `SEPAY_API_KEY`.
4. Deploy functions; tạo webhook SePay trỏ tới `bankWebhook`.
5. Build: `flutter build apk --release --dart-define-from-file=.env.json --dart-define=PHIMHAY_BANK=true`.

## Kiểm tra
- `node --test` cho `bank.js`; test Flutter cho VietQR, cubit, trang chuyển khoản.
- Chạy cả luồng trên **Firebase Emulator** (không cần Blaze): tạo đơn → giả webhook SePay → `premium/{uid}` xuất hiện.
- Chuyển tiền thật: chỉ sau khi bạn làm xong phần "tự làm".
