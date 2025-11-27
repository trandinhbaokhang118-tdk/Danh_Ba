# 📊 Kiểm Tra Hiển Thị Danh Sách Liên Hệ

## 🎯 Mục Đích

Kiểm tra xem danh sách liên hệ từ Supabase có hiển thị đúng trên màn hình danh bạ không.

## ✅ Checklist

### 1. Kiểm Tra Kết Nối Database

- [ ] Mở app Flutter
- [ ] Xem widget **"Trạng thái Database"** màu xanh ở đầu màn hình
- [ ] Phải hiện: ✅ Đã kết nối - User: [email]

### 2. Kiểm Tra Số Lượng Contacts

Widget sẽ hiện:

- **"Số liên hệ: X"**
- Nếu X = 0 → Không có data
- Nếu X > 0 → Có data nhưng không hiển thị

### 3. Thêm Dữ Liệu Mẫu

Nếu "Số liên hệ: 0":

- Nhấn nút **"Thêm dữ liệu mẫu"** trong widget debug
- Hoặc nhấn nút ➕ **Thêm** ở góc phải dưới
- Nhập thông tin contact thủ công

### 4. Kiểm Tra Log

Mở terminal và xem log:

```
✅ User ID: xxx - Bắt đầu seed contacts...
✅ Seed contacts hoàn tất
```

Hoặc:

```
⚠️ User chưa đăng nhập, không thể seed contacts
```

## 🔍 Debug Steps

### A. Nếu "❌ Chưa đăng nhập"

**Giải pháp:**

1. Kiểm tra file auth gate
2. Đảm bảo đã login trước khi vào màn hình danh bạ
3. Check Supabase auth trong Dashboard

### B. Nếu "✅ Kết nối OK" nhưng Số liên hệ = 0

**Giải pháp:**

1. Nhấn nút "Thêm dữ liệu mẫu"
2. Kiểm tra Supabase Table Editor:
   - Vào Supabase Dashboard
   - Table Editor → contacts
   - Xem có records nào không
3. Check RLS policies:

   ```sql
   SELECT * FROM contacts WHERE user_id = auth.uid();
   ```

### C. Nếu Có Số Liên Hệ > 0 Nhưng Không Hiển Thị

**Nguyên nhân có thể:**

1. ContactListView bị lỗi render
2. Schema không khớp (first_name vs name)
3. RLS policy chặn query

**Debug:**

1. Xem console log có lỗi không
2. Check terminal output
3. Verify schema đã chạy migration chưa

### D. Lỗi Query Database

**Nếu thấy lỗi:**

```
column "name" does not exist
```

→ Chạy migration: `supabase/migrate_to_simple_contacts.sql`

```
could not find the 'blocked' column
```

→ Chạy: `supabase/add_missing_columns.sql`

## 📱 Test Flow Hoàn Chỉnh

### Bước 1: Khởi Động App

```powershell
flutter run
```

### Bước 2: Login

- Đăng nhập với email/password
- Hoặc dùng OAuth

### Bước 3: Vào Màn Hình Danh Bạ

- Màn hình chính sẽ hiện
- Widget debug màu xanh ở trên
- ContactListView ở dưới

### Bước 4: Kiểm Tra Trạng Thái

- Đọc thông tin trong widget debug
- Số liên hệ: ?
- User: ?

### Bước 5: Thêm Data (Nếu Cần)

**Cách 1:** Qua App

- Nhấn nút "Thêm dữ liệu mẫu" trong widget
- Hoặc dùng FAB ➕ để thêm thủ công

**Cách 2:** Qua SQL

```sql
-- Chạy trong Supabase SQL Editor
SELECT * FROM seed_sample_contacts();
```

### Bước 6: Verify

- Pull to refresh
- Nhấn nút refresh trong widget debug
- Xem danh sách hiện ra chưa

## 🐛 Common Issues

### Issue 1: Widget Debug Không Hiện

- Check import: `import '../widgets/debug_contact_info.dart';`
- Verify file đã tạo đúng path
- Hot restart app

### Issue 2: Loading Mãi Không Xong

- Check Supabase connection
- Verify network
- Xem console có lỗi timeout không

### Issue 3: Empty State Hiện Mãi

- Data đã có nhưng ContactListView không render
- Check `_status` trong ContactListView
- Add breakpoint trong `_fetch()` method

### Issue 4: Lỗi RLS Permission

```
new row violates row-level security policy
```

→ Check policies trong Supabase:

```sql
SELECT * FROM pg_policies WHERE tablename = 'contacts';
```

## 🎨 UI States

### Loading State

```
┌─────────────────────────────┐
│ [Spinner] Đang tải...       │
└─────────────────────────────┘
```

### Empty State

```
┌─────────────────────────────┐
│    📇                        │
│  Danh bạ trống              │
│  Thêm liên hệ để bắt đầu    │
│  [Button: Thêm liên hệ]     │
└─────────────────────────────┘
```

### Loaded State

```
┌─────────────────────────────┐
│ [Search: 🔍 Tìm kiếm...]    │
├─────────────────────────────┤
│ A                           │
│ • An Nguyen ⭐              │
│ • Anh Tran                  │
├─────────────────────────────┤
│ B                           │
│ • Binh Le                   │
└─────────────────────────────┘
```

## 🗑️ Xóa Widget Debug Sau Khi Fix

Khi đã confirm data hiển thị OK:

```dart
// Xóa dòng này:
const DebugContactInfo(),

// Chỉ giữ:
ContactListView(searchText: _searchController.text),
```

## 📊 Expected Behavior

Sau khi fix xong, màn hình danh bạ sẽ:

- ✅ Hiện danh sách contacts từ Supabase
- ✅ Group theo chữ cái đầu (A, B, C...)
- ✅ Hỗ trợ search realtime
- ✅ Swipe để favorite/delete
- ✅ Pull to refresh
- ✅ Realtime update khi có thay đổi

---

**Next Steps:**

1. Chạy app và xem widget debug
2. Follow checklist trên
3. Fix issues nếu có
4. Test đầy đủ các tính năng
5. Xóa widget debug khi OK

Done! 🎉
