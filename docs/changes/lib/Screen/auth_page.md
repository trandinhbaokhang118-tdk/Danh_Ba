# README – lib/Screen/auth_page.dart

Mục đích: Đăng nhập/Đăng ký email-password, hiển thị vai trò user/admin.

Cập nhật (2025-08-10)

- Tạo StatefulWidget chuẩn; form đăng nhập/đăng ký; hiển thị vai trò từ users_meta.
- Nút đăng xuất; lắng nghe authStateChanges để cập nhật thông tin người dùng.

Hướng dẫn cập nhật

- Nếu thêm luồng SSO (Google), mở rộng AuthService và thêm nút tương ứng.
