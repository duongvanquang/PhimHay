# VietQR chuyển khoản (ngoài store) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Bán "Gỡ quảng cáo" 49.000 ₫ bằng chuyển khoản VietQR + SePay webhook, chỉ khi build với `PHIMHAY_BANK=true`.
**Architecture:** Cloud Functions (`bankOrderCreate`, `bankWebhook`) giữ đơn `orders/{code}`; webhook ghi `purchases/bank_{code}` + `premium/{uid}` (cùng chỗ với gói store) → `PremiumCubit` đang nghe `premium/{uid}` tự bật Premium.
**Tech Stack:** Node 22, firebase-functions 6.6.0, firebase-admin 13.10.0 (như Lumora); Flutter `cloud_functions`, `qr_flutter`.
**Spec:** `docs/superpowers/specs/2026-11-30-vietqr-bank-transfer-design.md` · Mẫu: `~/Desktop/lumora/functions/bank.js`, `index.js:228-318`, `lib/services/vietqr.dart`.

## Global Constraints
- Mã đơn `PHM` + 8 ký tự từ `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`; hạn 30 phút; tối đa 10 đơn chờ / người.
- Sản phẩm `phimhay_remove_ads` giá `49000` (VND).
- Vùng functions `asia-southeast1`. Secret `SEPAY_API_KEY`; header `Authorization: Apikey <key>`.
- `functions/.env` (BANK_BIN, BANK_ACCOUNT, BANK_NAME, BANK_OWNER) không đưa lên Git; người dùng tự điền.
- Cờ app `PHIMHAY_BANK` mặc định `false`.

## Review Focus
1. SePay gửi lại cùng giao dịch (retry) → chỉ xử lý 1 lần (emulator test gửi 2 lần).
2. Chuyển thiếu tiền → không gỡ quảng cáo, đơn `underpaid` (node test + emulator).
3. Nội dung chuyển khoản bị ngân hàng chèn chữ / viết thường → vẫn nhận mã (node test `findCodes`).
4. Người đã gỡ quảng cáo tạo đơn → bị từ chối; tiền đến cho đơn của người đã gỡ (mua qua store trong lúc chờ) → không ghi đè, log hoàn tiền (node test `settle`).
5. Webhook sai khóa / không phải tiền vào / sai số tài khoản → không đụng dữ liệu (emulator).

## Tasks
1. `functions/bank.js` + `functions/test/bank.test.js` (node:test) — makeCode, findCodes, createOrder, sameKey, settle.
2. `functions/index.js` — `bankOrderCreate`, `bankWebhook`, `settleOrder` (transaction, lock `processed/{sha256}`); `package.json`, `.gitignore`; `firebase.json` functions + emulators.
3. App: `AppConfig.bankTransfer`, `BankOrder`, `vietqr.dart` (+ test CRC "123456789" → `29B1`), `BankOrderService` (+ fake), `BankCheckoutCubit` (+ test), `BankCheckoutPage` (+ widget test), `PremiumSection` mở trang khi cờ bật.
4. `firestore.rules`: ghi chú `orders`, `processed` chỉ server (mặc định chặn).
5. `functions/test/emulator.js` — đăng ký 2 user, tạo đơn, webhook đủ/thiếu/lặp/sai khóa, kiểm `premium/{uid}`.
6. `flutter analyze`, `flutter test`, `node --test`, emulator; review cuối.
