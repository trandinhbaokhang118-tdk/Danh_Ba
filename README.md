# danhba

Ứng dụng Flutter quản lý Danh bạ.

## Tài liệu

- docs/README.md: Mục lục tài liệu dự án (kiến trúc, how-to, conventions, testing, troubleshooting, examples, scripts).
- docs/processing.md: Kế hoạch tiến trình (checklist các hạng mục còn thiếu). Agent sẽ đọc file này để thực thi tuần tự và cập nhật workflow/learn.md + tài liệu liên quan.

## Bắt đầu

- flutter pub get
- flutter analyze
- flutter run -d chrome --release

## Xác thực SMS thật (Firebase Phone Auth)

Yêu cầu cấu hình trên Firebase Console và app:

1) Bật Phone (SMS) trong Authentication → Sign-in method.
2) Web: thêm domain dev (vd: localhost) vào Authorized domains.
3) Android: thêm SHA-1 và SHA-256 vào Project settings → Android app; tải về `android/app/google-services.json` mới.
4) iOS: cập nhật `GoogleService-Info.plist` và URL Schemes (REVERSED_CLIENT_ID).
5) Bật App Verification (reCAPTCHA/DeviceCheck/Play Integrity) theo nền tảng.

Cách dùng trong app:

- Vào màn Đăng nhập → bấm nút “SMS”.
- Nhập số điện thoại đầy đủ mã quốc gia (vd: +84xxxxxxxxx).
- Nhận mã SMS và nhập vào ô “Mã SMS”, bấm “Xác nhận mã”.
- Thành công sẽ điều hướng về màn hình chính (dựa trên `authStateChanges`).

Lưu ý/Troubleshooting:

- Web: nếu không thấy reCAPTCHA hoặc chặn popup, kiểm tra ad-blocker và Authorized domains.
- Android: nếu không nhận SMS hoặc auto-verify, kiểm tra SHA-1/SHA-256 và Play Services.
- iOS: đảm bảo cấu hình APNs/DeviceCheck (tuỳ yêu cầu), URL Schemes chính xác.
- Dev/test: có thể dùng “Phone numbers for testing” trong Firebase để không tốn SMS thật.

## Tính năng chính

- Quản lý danh bạ theo nhiều danh sách (Firestore) với đường dẫn: contact/listcontact/lists/\<listId\>/items
- Tìm kiếm nhanh, chỉ mục A–Z, đánh dấu ưa thích
- Đăng nhập: Email/Password, Google, SĐT (SMS) Web/Mobile
- Bàn phím số kiểu vòng xám; Gần đây có lọc tất cả/nhỡ
- Nhấn giữ liên hệ để mở popup xoá (chữ màu đen); chạm để vào trang Chi tiết liên lạc
- Trang Chi tiết liên lạc: AppBar mũi tên quay lại và nút sửa; avatar; tên ở dòng đầu; hàng biểu tượng Gọi/Nhắn tin/Video/Xoá; dưới có Số điện thoại, Ghi chú; hành động phụ: Gửi tin nhắn, Chia sẻ liên hệ, Thêm/Bỏ ưa thích, Liên hệ khẩn cấp, Chặn người gọi, Thêm vào danh sách

## Cấu trúc dữ liệu liên hệ

- Trường: name, phone, avatar, isFavorite, note, isEmergency, isBlocked
