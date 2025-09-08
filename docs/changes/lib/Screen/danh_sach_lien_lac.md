# Màn hình Danh sách liên hệ (Contact Lists)

Mục đích: Màn hình quản lý các Danh sách liên hệ (Contact Lists)

- Tạo mới danh sách, hiển thị danh sách hiện có từ Firestore.
- Cấu trúc Firestore: contact/listcontact/lists (mỗi doc là 1 list).
- Khi chọn list, gọi callback onSelect(list) để màn hình Danh bạ đổi nguồn items sang items_{listId}.
