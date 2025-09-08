# README – lib/Screen/danh_ba.dart

Mục đích: Màn hình Danh bạ (hiển thị, yêu thích, xóa, realtime).

Cập nhật (2025-08-10)

- Chuyển sang dùng ContactService thay vì gọi Firestore trực tiếp.
- Thêm toggle yêu thích (IconButton trailing).
- Thêm xác nhận xóa (AlertDialog) và xóa qua service.
- Sắp xếp danh bạ: ưu tiên yêu thích, sau đó theo tên.
- Tích hợp stream watchContacts() và StreamBuilder để cập nhật realtime.
- Pull-to-refresh vẫn hỗ trợ qua getContacts().

Hướng dẫn cập nhật

- Khi đổi nguồn dữ liệu, chỉ cần cập nhật ContactService/Factory; UI giữ nguyên.
