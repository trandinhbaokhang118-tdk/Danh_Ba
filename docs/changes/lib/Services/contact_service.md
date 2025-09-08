# README – lib/Services/contact_service.dart

Mục đích: Abstraction dữ liệu danh bạ.

Cập nhật (2025-08-10)

- Thêm `Stream<List<Contact>> watchContacts()` để hỗ trợ realtime UI.

Hướng dẫn cập nhật

- Mọi service triển khai cần đồng bộ cả get/add/update/delete và watchContacts.
