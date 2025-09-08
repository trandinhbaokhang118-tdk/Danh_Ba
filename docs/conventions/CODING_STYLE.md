# Quy ước code

- Ưu tiên const constructors, const widgets.
- Không dùng BuildContext sau await (check mounted, hoặc giữ trước Navigator).
- Hạn chế setState lặp lại; gom cập nhật vào một setState.
- Đổi tên biến rõ nghĩa, tránh viết tắt khó hiểu.
