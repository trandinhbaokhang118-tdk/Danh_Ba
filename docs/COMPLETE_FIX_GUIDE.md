# ✅ GIẢI PHÁP HOÀN CHỈNH - LỖI THÊM LIÊN HỆ

## 🎯 Tình Huống

Bạn đang gặp lỗi khi thêm liên hệ trong Flutter app. Có 2 loại lỗi phổ biến:

### Lỗi A: `Could not find the 'blocked' column`

→ **Nguyên nhân:** Thiếu cột trong bảng
→ **Fix:** Thêm cột vào bảng hiện có

### Lỗi B: `column "name" does not exist`  ⭐ (Bạn đang gặp cái này)

→ **Nguyên nhân:** Schema không khớp (first_name vs name)
→ **Fix:** Tạo lại bảng với cấu trúc đúng

---

## 🚀 HƯỚNG DẪN FIX (5 PHÚT)

### Bước 1: Xác Định Lỗi

Nếu thấy: `column "name" does not exist` → Làm theo hướng dẫn dưới

### Bước 2: Backup Data (Nếu Cần)

```sql
-- Chạy trong Supabase SQL Editor để xem data hiện tại
SELECT * FROM contacts;
```

Nếu có data quan trọng → Copy ra file text trước khi tiếp tục.

### Bước 3: Chạy Migration

1. Mở **Supabase Dashboard**: <https://supabase.com>
2. Chọn project của bạn
3. Click **SQL Editor** (icon ⚡ bên trái)
4. Mở file: `supabase/migrate_to_simple_contacts.sql`
5. Copy **TOÀN BỘ** nội dung
6. Paste vào SQL Editor
7. Click nút **RUN** ▶️ màu xanh

### Bước 4: Verify Schema

Chạy query này để check:

```sql
SELECT column_name, data_type 
FROM information_schema.columns
WHERE table_name = 'contacts' 
ORDER BY ordinal_position;
```

Phải thấy cột `name` (không phải first_name/last_name)

### Bước 5: Seed Data Mẫu (Optional)

```sql
-- Copy từ file: supabase/seed_contacts.sql
-- Hoặc chạy lệnh này để thêm 1 contact test:
INSERT INTO contacts (user_id, name, phone, email, favorite)
VALUES (auth.uid(), 'Test Contact', '0123456789', 'test@example.com', true);
```

### Bước 6: Restart Flutter App

```powershell
# Stop app (Ctrl+C trong terminal)
# Chạy lại:
flutter run
```

⚠️ **Lưu ý:** Phải RESTART, không chỉ hot reload!

---

## ✅ Kiểm Tra Sau Khi Fix

Thử các tính năng sau:

### 1. Thêm Liên Hệ Mới

- Nhập tên, số điện thoại, email
- Nhấn nút Lưu
- ✅ Không có lỗi

### 2. Tìm Kiếm

- Gõ tên hoặc số vào thanh search
- ✅ Hiện đúng kết quả

### 3. Đánh Dấu Ưa Thích

- Nhấn icon ⭐ trên contact
- ✅ Contact được đánh dấu

### 4. Đánh Dấu Khẩn Cấp

- Vào chi tiết contact
- Nhấn nút "Khẩn cấp"
- ✅ Có tag ⚠️ KHẨN

### 5. Chặn Contact

- Vào chi tiết contact
- Nhấn nút "Chặn"
- ✅ Có tag 🚫 CHẶN

### 6. Xóa Contact

- Swipe trái hoặc nhấn nút xóa
- ✅ Contact biến mất (soft delete)

---

## 📁 Cấu Trúc Bảng Mới

```sql
contacts (
  id              UUID PRIMARY KEY
  user_id         UUID (foreign key → auth.users)
  name            VARCHAR(255) NOT NULL      ← Cột mới (thay first_name/last_name)
  phone           VARCHAR(50)
  email           VARCHAR(255)
  note            TEXT
  avatar_url      TEXT
  favorite        BOOLEAN DEFAULT FALSE
  emergency       BOOLEAN DEFAULT FALSE      ← Cột mới
  blocked         BOOLEAN DEFAULT FALSE      ← Cột mới
  deleted         BOOLEAN DEFAULT FALSE      ← Cột mới
  created_at      TIMESTAMP
  updated_at      TIMESTAMP
)
```

### So Sánh Với Bảng Cũ

| Bảng Cũ | Bảng Mới |
|----------|----------|
| first_name + last_name | **name** (single field) |
| is_favorite | **favorite** |
| notes | **note** |
| ❌ Không có | **emergency** |
| ❌ Không có | **blocked** |
| ❌ Không có | **deleted** |

---

## 🔧 Files Trong Dự Án

### SQL Scripts

1. **`supabase/migrate_to_simple_contacts.sql`** ⭐⭐⭐
   - Chạy file này để fix lỗi
   - Xóa bảng cũ + tạo bảng mới
   - Tự động setup indexes, RLS, triggers

2. **`supabase/schema_contacts_simple.sql`**
   - Schema đầy đủ (không xóa data)
   - Backup reference

3. **`supabase/seed_contacts.sql`**
   - Data mẫu để test
   - 4-5 contacts mẫu

4. **`supabase/add_missing_columns.sql`**
   - Chỉ dùng cho Lỗi A (blocked column)
   - KHÔNG dùng cho Lỗi B này

### Documentation

1. **`FIX_ERROR.md`** (file này)
   - Quick reference

2. **`docs/FIX_NAME_COLUMN_ERROR.md`**
   - Chi tiết đầy đủ
   - Troubleshooting

3. **`docs/FIX_BLOCKED_COLUMN_ERROR.md`**
   - Fix lỗi khác

---

## 🆘 Troubleshooting

### Vẫn Lỗi Sau Khi Chạy Migration?

**1. Check bảng có tồn tại không:**

```sql
SELECT tablename FROM pg_tables 
WHERE schemaname = 'public' AND tablename = 'contacts';
```

**2. Check RLS policies:**

```sql
SELECT * FROM pg_policies WHERE tablename = 'contacts';
```

**3. Test quyền insert thủ công:**

```sql
INSERT INTO contacts (user_id, name) 
VALUES (auth.uid(), 'Test');
```

### Lỗi Permission Denied?

→ RLS policy chưa đúng. Chạy lại migration script (nó sẽ tạo policies).

### Lỗi Foreign Key Constraint?

→ auth.users không có record. Đảm bảo đã đăng nhập trong app trước khi thêm contact.

### App Vẫn Crash Sau Khi Fix?

1. **Clean build:**

   ```powershell
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Check Supabase connection:**
   - Xem log trong terminal
   - Verify SUPABASE_URL và SUPABASE_ANON_KEY trong code

---

## 📞 Support

Nếu vẫn gặp vấn đề:

1. Check file `docs/FIX_NAME_COLUMN_ERROR.md` (chi tiết hơn)
2. Verify schema trong Supabase Dashboard → Table Editor
3. Xem logs trong Supabase Dashboard → Logs → Postgres Logs

---

**Tóm tắt siêu ngắn:**

1. Chạy `migrate_to_simple_contacts.sql` ✅
2. Restart app 🔄
3. Test thêm contact 📱
4. Done! 🎉
