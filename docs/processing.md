# Kế hoạch tiến trình (processing)

Tài liệu này là checklist các hạng mục còn thiếu/đang làm của dự án Danh bạ. Mỗi mục có tiêu chí hoàn thành (DoD) và các bước cụ thể. Sau khi hoàn tất, tích dấu [x], ghi ngày và cập nhật learn.md/README.

Lưu ý: Đây là kế hoạch thủ công, không tự động chạy. Agent sẽ đọc file này, chọn mục tiếp theo, thực hiện, rồi cập nhật trạng thái và tài liệu liên quan.

---

## 0) Nguyên tắc thực thi của Agent

- Đọc file này, chọn hạng mục ưu tiên cao nhất chưa hoàn thành.
- Thực hiện tối thiểu thay đổi cần thiết, không phá vỡ code hiện có.
- Chạy quality gates: analyze, (tuỳ chọn) test, chạy web/ứng dụng nhẹ để smoke test.
- Ghi lại vào `workflow/learn.md` (mục "Thay đổi chính" và "Lỗi tiêu biểu" nếu có).
- Cập nhật trạng thái trong file này (đánh dấu [x], thêm ngày) và bổ sung liên kết tới PR/commit nếu có.
- Cập nhật docs/README.md và README.md nếu có thay đổi đáng kể về cách dùng.

---

## 1) Cấu hình Firebase Providers (BẮT BUỘC)

- [ ] Bật Google Sign-In và Phone (SMS) trên Firebase Console.
- [ ] Web: thêm domain vào Authorized domains; kiểm tra localhost khi dev.
- [ ] Android: thêm SHA-1/SHA-256; tải lại `android/app/google-services.json`.
- [ ] iOS: cập nhật `GoogleService-Info.plist` và URL Schemes (REVERSED_CLIENT_ID).
- [ ] Phone: bật app verification (reCAPTCHA/DeviceCheck/Play Integrity).
- DoD: Đăng nhập Google/Phone thành công trên Web + Android (hoặc iOS) trong môi trường dev.

## 2) Quy tắc bảo mật Firestore (Security Rules)

- [ ] Soạn thảo rules cho các collection: `contact/listcontact/lists` và `contact/listcontact/items_{listId}`.
- [ ] Chỉ cho phép truy cập dữ liệu của chính người dùng (nếu tách theo uid) hoặc đảm bảo ràng buộc quyền phù hợp.
- [ ] Thêm bước deploy rules (ghi chú trong docs).
- DoD: Có file rules đề xuất và hướng dẫn deploy; qua được kiểm tra cơ bản bằng Firebase Emulator hoặc mô tả test thủ công.

## 3) Lưu danh sách đang chọn (Persist current list)

- [x] Lưu `listId` hiện tại vào SharedPreferences (hoặc Firestore userPrefs) khi thay đổi.
- [x] Khôi phục `listId` khi mở lại app trước khi gọi `watchContacts`.
- DoD: App mở lại vẫn giữ đúng danh sách đã chọn trước đó. (Đạt)

## 4) Chỉ mục A–Z có header nhóm

- [x] Thêm header chữ cái (A, B, C, ...) vào danh sách liên hệ (section headers).
- [x] Đảm bảo index bên phải và header hoạt động đồng bộ sau khi lọc/tìm kiếm.
- DoD: Nhìn rõ các nhóm theo chữ cái; chạm chỉ mục cuộn đến đúng nhóm. (Đạt)

## 5) Tối ưu tìm kiếm (Debounce & hiệu năng)

- [x] Áp dụng debounce khi nhập ô tìm kiếm để giảm re-render.
- [ ] Với danh sách lớn, cân nhắc tách lọc sang isolate (tuỳ quy mô).
- DoD: Nhập nhanh không giật lag, khung hình ổn định. (Ổn ở quy mô hiện tại)

## 6) Kiểm thử cơ bản

- [x] Unit test cơ bản cho model `Contact` và `FakeContactService`.
- [ ] Unit test cho `FirestoreListContactService` (có thể mock Firestore hoặc dùng fake layer).
- [ ] Widget test đơn giản cho màn Danh bạ (render, filter).
- DoD: Các test chạy pass cục bộ (flutter test). (Một phần đạt)

## 7) i18n và Việt hoá UI

- [ ] Bật `flutter_localizations` và `intl`.
- [ ] Tạo ARB cho `vi` (và `en` nếu cần); thay các chuỗi hard-code bằng l10n.
- DoD: App hiển thị tiếng Việt từ gói l10n; dễ mở rộng ngôn ngữ sau này.

## 8) Xử lý lỗi & Thông báo người dùng

- [ ] Chuẩn hoá bắt lỗi từ Auth/Firestore và hiển thị SnackBar/Toast hợp lý.
- [ ] Ghi log ngắn gọn; tránh lộ thông tin nhạy cảm.
- DoD: Lỗi phổ biến có thông báo thân thiện; không crash không cần thiết.

## 9) CI cơ bản (tuỳ chọn)

- [ ] Thêm pipeline đơn giản: chạy analyze + test (GitHub Actions/YAML, chỉ tài liệu nếu không dùng GH).
- DoD: Có hướng dẫn thiết lập CI; pipeline chạy được trên repo phù hợp.

## 10) ADR & Tài liệu hoá mở rộng

- [ ] ADR-0002: Cấu trúc Firestore `items_{listId}` và lý do thiết kế.
- [ ] Cập nhật OVERVIEW.md kèm sơ đồ Mermaid (hoặc mô tả text nếu chưa bật Mermaid).
- DoD: Có ADR và sơ đồ/miêu tả kiến trúc cập nhật.

---

## Cập nhật gần đây

- 2025-08-13: Trang Chi tiết liên lạc hoàn thiện (AppBar back + sửa, avatar, tên, dãy icon gọi/nhắn/video/xoá, SĐT, ghi chú, hành động phụ: gửi tin nhắn, chia sẻ, ưa thích, khẩn cấp, chặn, thêm vào danh sách).
- 2025-08-13: Nhấn giữ item danh bạ hiển thị popup xác nhận xoá với chữ màu đen.
- 2025-08-13: [Tester] Rà soát: Đã có lưu/khôi phục listId, header A–Z, debounce tìm kiếm; thiếu i18n, thiếu test cho Firestore service, chưa có Security Rules triển khai.

---

## Theo dõi tiến độ (mẫu ghi chú)

- 2025-08-11: Khởi tạo processing.md. Trạng thái: đang lập kế hoạch.
- YYYY-MM-DD: [x] Hoàn tất mục X – mô tả ngắn; cập nhật learn.md + README.
