# Chuyển khoản duyệt tay (miễn phí, gói Spark) — thiết kế ngắn

Ngày: 2026-11-30 · Trạng thái: đã chọn trong chat ("Làm duyệt tay", theo mẫu Lumora `FirestoreBankTransfer` + trang Quản trị)

## Mục đích
Bán "Gỡ quảng cáo" 49.000 ₫ bằng chuyển khoản VietQR **không cần Cloud Functions / SePay / Blaze**.
Chủ app tự xem app ngân hàng rồi bấm **Duyệt** trong trang **Quản trị** của PhimHay.
Chế độ tự động (SePay, đã viết) giữ lại, bật bằng `PHIMHAY_BANK_AUTO=true` khi có Blaze.

## Luồng
1. Người mua (đã đăng nhập) mở trang chuyển khoản → app tự tạo `bankOrders/{PHMxxxxxxxx}`
   `{uid, email, productId, amount: 49000, status: 'pending', createdAt}` (quy tắc ép đúng giá, đúng người).
2. Mã VietQR tạo trên máy từ thông tin ngân hàng build vào app (`BANK_BIN`, `BANK_ACCOUNT`, `BANK_NAME`, `BANK_OWNER`
   qua `--dart-define-from-file`, ví dụ dùng chung file của Lumora).
3. Người mua chuyển khoản; bấm "Tôi đã chuyển khoản" → app đọc đơn: chưa duyệt / đã duyệt / bị từ chối.
4. Chủ app (có tài liệu `admins/{uid}`, tạo tay trên Firebase Console) vào **ảnh đại diện → Quản trị**:
   danh sách đơn chờ (mã, email, số tiền, giờ), tìm theo mã, **Duyệt** (hỏi xác nhận) / **Từ chối**.
5. Duyệt = một giao dịch: đơn → `paid` (+ `handledBy`, `handledAt`), tạo `purchases/bank_{mã}` và `premium/{uid người mua}`.
   App người mua đang nghe `premium/{uid}` → tự gỡ quảng cáo.
6. Người mua đã gỡ quảng cáo từ trước → không duyệt được, báo admin từ chối và hoàn tiền.

## Quy tắc Firestore (thêm)
- `admins/{uid}`: chỉ chính người đó đọc; không ai ghi từ app.
- `bankOrders/{code}`: người mua tạo đúng mẫu; người mua đọc đơn của mình; admin đọc/list tất cả; chỉ admin đổi
  `pending` → `paid` / `rejected` một lần; không ai xóa.
- `purchases/bank_*`: chỉ admin tạo, đơn tương ứng phải `paid` và cùng người mua (chặn luôn lỗi người dùng tự tạo trước).
- `premium/{uid}`: thêm đường cho admin tạo khi `purchases/bank_*` (sau giao dịch) thuộc đúng người đó; admin được đọc.

## Không làm
- Hoàn tiền trong app (hoàn tay qua ngân hàng).
- Thông báo đẩy cho admin khi có đơn mới.

## Kiểm tra
- Test quy tắc trên Firestore Emulator (`functions/test/rules.js`): tạo đơn đúng/sai, người mua tự duyệt (bị chặn),
  admin duyệt (được), duyệt lần hai (bị chặn), tự tạo `purchases/bank_*` (bị chặn).
- Test Dart: cubit chuyển khoản ở chế độ duyệt tay, cubit + trang Quản trị, nút Quản trị chỉ hiện cho admin.
- Chạy thử trên simulator: tài khoản A tạo đơn, tài khoản admin duyệt → A tự gỡ quảng cáo.
