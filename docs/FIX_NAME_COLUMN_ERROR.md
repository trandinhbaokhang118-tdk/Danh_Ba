# 🔧 FIX LỖI: column "name" does not exist

## ❌ Vấn Đề

```
ERROR: 42703: column "name" does not exist
```

Bảng `contacts` trong Supabase đang dùng cấu trúc **phức tạp** (`first_name`, `last_name`) nhưng code Flutter dùng cấu trúc **đơn giản** (`name`).

## ✅ Giải Pháp (Chọn 1)

### 🎯 Option 1: Tạo Lại Bảng Đơn Giản (KHUYẾN NGHỊ)

**Khi nào dùng:** DB trống hoặc data không quan trọng

**Bước 1:** Backup data (nếu cần)

```sql
-- Xuất data ra file trước khi xóa
SELECT * FROM contacts;
```

**Bước 2:** Chạy migration

1. Mở **Supabase Dashboard** → **SQL Editor**
2. Copy file: `supabase/migrate_to_simple_contacts.sql`
3. Paste và nhấn **RUN** ▶️

**Bước 3:** Seed data mẫu (optional)

1. Copy file: `supabase/seed_contacts.sql`
2. Paste và nhấn **RUN** ▶️

**Bước 4:** Restart app

```powershell
flutter run
```

---

### 🔄 Option 2: Sửa Code Để Dùng first_name/last_name

**Khi nào dùng:** Đã có data quan trọng trong bảng phức tạp

❗ **Không khuyến nghị** vì cần sửa nhiều file và schema hiện tại thiếu các cột `emergency`, `blocked`, `deleted`.

---

## 📋 Checklist Sau Khi Fix

Thử các tính năng:

- [ ] Thêm liên hệ mới (với tên đầy đủ)
- [ ] Tìm kiếm liên hệ
- [ ] Đánh dấu ⭐ ưa thích
- [ ] Đánh dấu ⚠️ khẩn cấp
- [ ] 🚫 Chặn liên hệ
- [ ] 🗑️ Xóa liên hệ (soft delete)

## 🔍 Verify Schema

Kiểm tra cấu trúc bảng đã đúng:

```sql
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'contacts'
ORDER BY ordinal_position;
```

**Kết quả mong đợi:**

```
id           | uuid      | NO
user_id      | uuid      | NO
name         | varchar   | NO    ← Phải là 'name', không phải 'first_name'
phone        | varchar   | YES
email        | varchar   | YES
note         | text      | YES
avatar_url   | text      | YES
favorite     | boolean   | NO
emergency    | boolean   | NO
blocked      | boolean   | NO
deleted      | boolean   | NO
created_at   | timestamp | NO
updated_at   | timestamp | NO
```

## 📁 Files SQL Liên Quan

1. **`supabase/migrate_to_simple_contacts.sql`** ⭐ (Dùng file này)
   - Xóa bảng cũ
   - Tạo bảng mới với cấu trúc đơn giản
   - Indexes + RLS policies + Triggers

2. **`supabase/schema_contacts_simple.sql`**
   - Schema đầy đủ (không xóa data cũ)
   - Dùng nếu bảng chưa tồn tại

3. **`supabase/seed_contacts.sql`**
   - Data mẫu để test
   - Chạy sau khi tạo bảng

4. **`supabase/add_missing_columns.sql`**
   - Không dùng cho case này
   - Chỉ thêm cột, không sửa cấu trúc

## ⚠️ Lưu Ý Quan Trọng

- **File migration sẽ XÓA toàn bộ data** trong bảng contacts cũ
- Nếu có data quan trọng → **backup trước**
- Sau khi chạy migration → **restart app** (không chỉ hot reload)
- RLS policies sẽ được tạo tự động → users chỉ thấy contact của mình

## 🆘 Nếu Vẫn Lỗi

1. Check xem bảng `contacts` có tồn tại không:

   ```sql
   SELECT * FROM information_schema.tables 
   WHERE table_name = 'contacts';
   ```

2. Check RLS policies:

   ```sql
   SELECT * FROM pg_policies 
   WHERE tablename = 'contacts';
   ```

3. Test quyền insert:

   ```sql
   INSERT INTO contacts (user_id, name, phone) 
   VALUES (auth.uid(), 'Test', '0123456789');
   ```

---

**TL;DR:**

1. Chạy `migrate_to_simple_contacts.sql` trong Supabase SQL Editor
2. Restart app
3. Done! ✅
