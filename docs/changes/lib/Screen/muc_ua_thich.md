# README – lib/Screen/muc_ua_thich.dart

Mục đích: Danh sách liên hệ ưa thích.

Cập nhật (2025-08-10)

- Viết lại thành StatefulWidget; tải danh bạ từ ContactService, lọc isFavorite.
- Hỗ trợ toggle yêu thích, xóa với xác nhận, và pull-to-refresh.
- Điều hướng sang ChiTietLienLac khi chạm.

Hướng dẫn cập nhật

- Nếu muốn realtime, có thể chuyển sang dùng StreamBuilder tương tự Danh bạ.
