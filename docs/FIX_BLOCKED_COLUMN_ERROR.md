# Fix Lỗi "Could not find the 'blocked' column"

## Nguyên Nhân

Bảng `contacts` trong Supabase thiếu các cột: `emergency`, `blocked`, `deleted`

## Cách Fix (Chọn 1 trong 2 cách)

### Cách 1: Thêm Cột Vào Bảng Hiện Tại (Nhanh)

1. Mở **Supabase Dashboard** → chọn project của bạn
2. Vào **SQL Editor** (icon búa 🔨 bên trái)
3. Copy toàn bộ nội dung file: `supabase/add_missing_columns.sql`
4. Paste vào SQL Editor và nhấn **RUN**

File này sẽ:

- Thêm cột `emergency`, `blocked`, `deleted` vào bảng `contacts`
- Tạo indexes để tăng tốc query
- Set giá trị mặc định cho các bản ghi cũ

### Cách 2: Tạo Lại Bảng Từ Đầu (Khuyến Nghị Nếu DB Trống)

1. Mở **Supabase Dashboard** → SQL Editor
2. **XÓA** bảng contacts cũ (nếu có):

   ```sql
   DROP TABLE IF EXISTS contacts CASCADE;
   ```

3. Copy toàn bộ nội dung file: `supabase/schema_contacts_simple.sql`
4. Paste và nhấn **RUN**

File này sẽ tạo bảng mới với:

- Tất cả cột cần thiết (name, phone, email, note, avatar_url)
- Các cột trạng thái (favorite, emergency, blocked, deleted)
- RLS policies bảo mật
- Indexes tối ưu
- Trigger auto-update timestamp

## Sau Khi Fix

1. **Restart app** (hot reload không đủ)
2. Thử thêm liên hệ mới
3. Kiểm tra các tính năng:
   - ✅ Thêm liên hệ
   - ✅ Đánh dấu ưa thích
   - ✅ Đánh dấu khẩn cấp (emergency)
   - ✅ Chặn liên hệ (blocked)
   - ✅ Xóa liên hệ (soft delete)

## Verify Schema

Kiểm tra cấu trúc bảng trong Supabase:

```sql
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'contacts'
ORDER BY ordinal_position;
```

Kết quả mong đợi:

```
id           | uuid      | NO  | uuid_generate_v4()
user_id      | uuid      | NO  | 
name         | varchar   | NO  |
phone        | varchar   | YES |
email        | varchar   | YES |
note         | text      | YES |
avatar_url   | text      | YES |
favorite     | boolean   | NO  | false
emergency    | boolean   | NO  | false
blocked      | boolean   | NO  | false
deleted      | boolean   | NO  | false
created_at   | timestamp | NO  | now()
updated_at   | timestamp | NO  | now()
```

## Các File SQL Liên Quan

- `supabase/add_missing_columns.sql` - Thêm cột vào bảng hiện tại
- `supabase/schema_contacts_simple.sql` - Schema đầy đủ tạo mới
- `supabase/seed_contacts.sql` - Seed dữ liệu mẫu

## Lưu Ý

- **Backup dữ liệu** trước khi chạy DROP TABLE
- Nếu đã có data quan trọng, dùng **Cách 1** (add columns)
- Nếu DB mới, dùng **Cách 2** (tạo mới) để có schema sạch

---
*Last updated: 26/11/2025*
