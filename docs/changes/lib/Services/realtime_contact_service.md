# README – lib/Services/realtime_contact_service.dart

Mục đích: Service Realtime Database.

Cập nhật (2025-08-10)

- Tạo service dùng FirebaseDatabase.instanceFor(databaseURL).
- Lưu theo `users/{uid}/contacts` nếu có đăng nhập; ngược lại dùng `publicContacts`.
- Triển khai đầy đủ CRUD và watchContacts qua onValue.

Hướng dẫn cập nhật

- Cập nhật rules để bảo vệ đường dẫn theo uid.
