# 🔧 FIX NHANH LỖI THÊM LIÊN HỆ

## Lỗi 1: `Could not find the 'blocked' column`

### Giải Pháp Nhanh (2 phút)

1. **Mở Supabase Dashboard** (supabase.com)
2. Vào project → **SQL Editor**
3. Copy & paste file: **`supabase/add_missing_columns.sql`**
4. Nhấn **RUN** ▶️
5. **Restart app Flutter**

### Chi Tiết

Bảng `contacts` thiếu 3 cột: `emergency`, `blocked`, `deleted`

File SQL đã tạo:

- ✅ `supabase/add_missing_columns.sql` - Thêm cột (dùng cái này)
- ✅ `supabase/schema_contacts_simple.sql` - Tạo bảng mới
- 📖 `docs/FIX_BLOCKED_COLUMN_ERROR.md` - Hướng dẫn chi tiết

### Verify

Sau khi chạy SQL, test:

```
✓ Thêm liên hệ mới
✓ Đánh dấu ưa thích (⭐)
✓ Đánh dấu khẩn cấp (⚠️)
✓ Chặn liên hệ (🚫)
```

Done! 🎉

---

## Lỗi 2: `column "name" does not exist`

### Giải Pháp (Tạo Lại Bảng)

1. **Mở Supabase Dashboard** (supabase.com)
2. Vào project → **SQL Editor**
3. Copy & paste file: **`supabase/migrate_to_simple_contacts.sql`**
4. Nhấn **RUN** ▶️ (⚠️ Xóa data cũ!)
5. **Restart app Flutter**

### Chi Tiết

Bảng hiện tại dùng `first_name` + `last_name`, nhưng code dùng `name`.

File migration sẽ:

- Xóa bảng cũ (first_name/last_name)
- Tạo bảng mới với cột `name`
- Thêm đầy đủ: emergency, blocked, deleted
- Tự động tạo indexes + RLS policies

📖 Hướng dẫn chi tiết: `docs/FIX_NAME_COLUMN_ERROR.md`

Done! 🎉
