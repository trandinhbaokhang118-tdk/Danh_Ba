# README – lib/Screen/ban_phim.dart

Mục đích: Bàn phím quay số, gọi, và thêm nhanh vào danh bạ.

Cập nhật (2025-08-10)

- Đơn giản UI: keypad dạng Grid 3x4, nút tròn, responsive theo kích thước.
- Thêm icon thêm liên hệ ở AppBar khi có số; chuyển sang ThemLienHePage để lưu qua ContactService.
- Bảo vệ BuildContext sau await bằng `context.mounted`.
- Web an toàn: dùng stub auth khi chưa cấu hình Firebase để tránh crash; chỉ ghi Firestore ngoài Web.

Hướng dẫn cập nhật

- Nếu đổi quy trình thêm số, cập nhật điều hướng sang màn hình form thích hợp.
