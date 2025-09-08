# ADR-0001: Dùng ServiceRegistry để chia sẻ instance services

Quyết định: Dùng singleton ServiceRegistry để chia sẻ `FirestoreListContactService` qua toàn app.

Lý do:

- Đồng bộ trạng thái (listId hiện tại) giữa nhiều màn hình.
- Tránh tạo mới service gây lệch dữ liệu.

Ảnh hưởng:

- Dễ mở rộng, nhưng cần quản lý vòng đời cẩn trọng khi thêm service mới.
