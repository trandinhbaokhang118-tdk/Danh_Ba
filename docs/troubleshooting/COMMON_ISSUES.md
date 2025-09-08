# Sự cố thường gặp

- Không đăng nhập được Google/Phone: kiểm tra bật provider, sha-1/sha-256 (Android), URL scheme (iOS), Authorized domains (Web).
- Web build báo cờ `--web-renderer` không hỗ trợ: bỏ cờ, chạy `flutter run -d chrome --release`.
- Danh sách không lọc: kiểm tra đã gọi `setCurrentList(list.id)` và stream cập nhật.
