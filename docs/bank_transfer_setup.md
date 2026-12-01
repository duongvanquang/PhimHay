# Bật chuyển khoản VietQR cho "Gỡ quảng cáo"

**Không bật trong bản đưa lên App Store / Google Play.** Hai cửa hàng không cho bán hàng hóa số bằng cổng
thanh toán riêng. Chỉ dùng cho bản APK cài ngoài. (Giống Lumora: `~/Desktop/lumora/docs/admin_setup.md`,
`~/Desktop/lumora/docs/bank_transfer_setup.md`.)

Có 2 chế độ:

| | **Duyệt tay** (mặc định) | **Tự động** (`PHIMHAY_BANK_AUTO=true`) |
|---|---|---|
| Ai duyệt | Bạn: xem app ngân hàng rồi bấm Duyệt trong app | SePay báo tiền về, server tự duyệt |
| Cần | Gói Spark (miễn phí) | Gói Blaze + SePay + Cloud Functions |

## A. Duyệt tay (miễn phí)

1. Firebase Console → project `flutter-2026-f11f5` → **Authentication → Users** → sao chép **User UID** của tài khoản bạn
   dùng để duyệt.
2. **Firestore Database → Start collection** → `admins` → Document ID = UID đó → thêm một trường bất kỳ (vd `name`) → Save.
3. Quy tắc bảo mật đã có sẵn (`firestore.rules`). Nếu sửa: `firebase deploy --only firestore:rules --project flutter-2026-f11f5`.
4. Build APK, đưa thông tin tài khoản nhận tiền vào app bằng file `.env` có `BANK_BIN`, `BANK_ACCOUNT`, `BANK_NAME`,
   `BANK_OWNER` (ví dụ dùng chung file của Lumora):
   ```bash
   flutter build apk --release --dart-define-from-file=.env.json --dart-define-from-file=/Users/duongvanquang/Desktop/lumora/functions/.env --dart-define=PHIMHAY_BANK=true
   ```
5. Duyệt đơn: mở app bằng tài khoản admin → **ảnh đại diện → Quản trị** → so mã đơn + số tiền với app ngân hàng →
   **Duyệt** (người mua tự gỡ quảng cáo) hoặc **Từ chối** (nhớ hoàn tiền nếu đã nhận).
   Người mua đã gỡ quảng cáo từ trước thì app không cho duyệt: hãy từ chối và hoàn tiền.

Thử trên máy (không đụng dữ liệu thật): `cd functions && npm run test:rules`.

## B. Tự động (SePay)

## Cần cài trên máy
- Node.js 22: `brew install node@22`, rồi thêm vào PATH: `export PATH="/opt/homebrew/opt/node@22/bin:$PATH"`.
- Java (cho Firestore Emulator): dùng sẵn bản của Android Studio:
  `export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"`.

## Bạn tự làm (có tiền thật / thông tin ngân hàng)
1. Firebase Console → project `flutter-2026-f11f5` → nâng lên gói **Blaze**, đặt cảnh báo ngân sách.
2. Đăng ký https://sepay.vn, liên kết **tài khoản ngân hàng nhận tiền**.
3. Chép `functions/.env.example` thành `functions/.env` rồi điền: mã BIN (NAPAS 6 số), số tài khoản (đúng như SePay
   báo), tên ngân hàng, tên chủ tài khoản IN HOA KHÔNG DẤU. **Không đưa file này lên Git** (đã có trong `.gitignore`).
4. Tự đặt khóa webhook (một chuỗi dài ngẫu nhiên):
   ```bash
   firebase functions:secrets:set SEPAY_API_KEY --project flutter-2026-f11f5
   ```

## Deploy
```bash
cd functions && npm install && npm test && cd ..
firebase deploy --only functions,firestore:rules --project flutter-2026-f11f5
```
Sau khi deploy, Firebase in ra URL của hàm `bankWebhook`.

## Nối SePay
SePay → Webhooks → thêm webhook tới URL `bankWebhook`, kiểu xác thực **API Key**, nhập đúng khóa ở bước 4,
chỉ chọn **tiền vào**.

## Build bản chuyển khoản tự động
```bash
flutter build apk --release --dart-define-from-file=.env.json --dart-define=PHIMHAY_BANK=true --dart-define=PHIMHAY_BANK_AUTO=true
```

## Thử trước khi mở bán
1. Thử trên máy (không cần Blaze): `cd functions && npm install && npm test && npm run test:emulator`.
   Xem giao diện với emulator: chạy `firebase emulators:start --only functions,firestore --project flutter-2026-f11f5`,
   rồi chạy app với `--dart-define=PHIMHAY_BANK=true --dart-define=PHIMHAY_EMULATOR=true` (mã QR chứa tài khoản giả,
   đừng chuyển tiền thật).
2. Cài APK, đăng nhập, bấm "Gỡ quảng cáo – 49.000 ₫", quét QR bằng app ngân hàng, **kiểm tra đúng tên người nhận**,
   chuyển thật một lần. Vài giây sau app tự hiện "Bạn đã gỡ quảng cáo".

## Hoàn tiền tay
Xem nhật ký Functions (Firebase Console → Functions → Logs) các dòng:
- `thiếu tiền` — tổng đã nhận chưa đủ; đơn `underpaid`. Người dùng mở lại trang sẽ thấy đúng mã cũ và số tiền còn
  thiếu, chuyển thêm là đủ. Nếu họ không chuyển thêm thì hoàn tiền.
- `chuyển dư` — đã gỡ quảng cáo; hoàn phần dư.
- `nhận tiền lần hai` — chuyển 2 lần cho cùng một đơn đã trả; hoàn lần sau.
- `tài khoản đã gỡ quảng cáo từ trước` — đã mua (vd: qua store) trong lúc chờ; đơn `refund`.
- `Tiền vào không khớp đơn nào` — nội dung thiếu/sai mã; tra theo SePay id / ref để hoàn hoặc xử lý tay.
- `khác BANK_ACCOUNT` — tiền vào tài khoản khác số trong `functions/.env`: kiểm tra lại `BANK_ACCOUNT`
  (đúng định dạng SePay gửi). Nếu dòng này xuất hiện với mọi giao dịch thì chưa ai được gỡ quảng cáo.

Rồi chuyển trả tiền từ app ngân hàng của bạn.
