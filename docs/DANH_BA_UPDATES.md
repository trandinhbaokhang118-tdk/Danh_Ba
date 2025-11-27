# Cập Nhật Màn Hình Danh Bạ

## Tổng Quan Thay Đổi (26/11/2025)

### 1. Màn Hình Danh Bạ (`lib/Screen/danh_ba.dart`)

#### Thay đổi header

- **Nút trở lại**: "< Danh Sách" (trước: icon chevron đơn)
- **Tiêu đề động**: Hiển thị tên danh sách hiện tại (mặc định: "Tất cả liên hệ")
- **Navigation**: Nhấn "< Danh Sách" → mở màn hình chọn danh sách lớn

#### Cấu trúc mới

```dart
leadingWidth: 140,
leading: TextButton.icon(
  icon: Icon(Icons.chevron_left),
  label: Text('Danh Sách'),
  onPressed: () => Navigator.push(...DanhSachLienLacScreen)
)
```

### 2. Màn Hình Danh Sách Lớn (`lib/Screen/danh_sach_lien_lac.dart`)

#### Cấu trúc phân cấp

- **Danh sách root**: "Tất cả liên hệ" (isRoot: true)
  - Có thể expand/collapse để hiện các danh sách con
- **Danh sách con đồng bộ** (khi expand root):
  - Google Contacts (provider: 'google')
  - Email Contacts (provider: 'email')
  - Cloud Backup (provider: 'supabase')
- **Danh sách cục bộ**: Các danh sách do người dùng tạo

#### Tính năng mới

1. **Expand/Collapse root list**: Nhấn vào "Tất cả liên hệ" để xem các nguồn đồng bộ
2. **Icon phân biệt**:
   - Root: `Icons.layers`
   - Google: `Icons.cloud`
   - Email: `Icons.email`
   - Supabase: `Icons.cloud_sync`
   - Local: `Icons.list_alt`
3. **Hiển thị thời gian đồng bộ**: "vừa xong", "3 giờ trước", "1 ngày trước"
4. **Indentation**: Danh sách con thụt lề trái 32px

#### Nhóm hiển thị

- **ĐỒNG BỘ**: Root list và các danh sách con
- **CỤC BỘ**: Danh sách local do người dùng tạo

### 3. Model Contact List (`lib/Models/contact_list.dart`)

#### Thuộc tính mới

```dart
class ContactList {
  final String id;
  final String name;
  final String provider; // 'local' | 'google' | 'supabase' | 'email'
  final String? parentId; // null nếu là root
  final DateTime? lastSyncedAt; // lần đồng bộ cuối
  final bool isRoot; // đánh dấu danh sách lớn
}
```

## Luồng Hoạt Động

1. **Mở app** → Màn hình danh bạ hiển thị "Tất cả liên hệ"
2. **Nhấn "< Danh Sách"** → Mở màn hình chọn danh sách
3. **Nhấn root "Tất cả liên hệ"** → Expand để xem Google, Email, Cloud
4. **Chọn danh sách con** → Quay lại danh bạ với tên mới
5. **Tạo danh sách local** → Hiện trong phần "CỤC BỘ"

## Kế Hoạch Tiếp Theo

### Cần làm

- [ ] Tạo bảng `contact_groups` trong Supabase
- [ ] RPC lấy danh sách thực từ DB
- [ ] OAuth đồng bộ Google Contacts
- [ ] Filter contacts theo list được chọn
- [ ] Cache danh sách đã chọn (SharedPreferences)
- [ ] Thêm badge số lượng liên hệ cho mỗi list
- [ ] Animation smooth khi expand/collapse
- [ ] Pull-to-refresh để đồng bộ

### SQL cần thiết

```sql
-- Tạo bảng nhóm/danh sách
CREATE TABLE contact_groups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  name VARCHAR(100) NOT NULL,
  provider VARCHAR(50) DEFAULT 'local',
  parent_id UUID REFERENCES contact_groups(id),
  is_root BOOLEAN DEFAULT FALSE,
  last_synced_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS policies
CREATE POLICY "Users manage own groups" ON contact_groups
  FOR ALL USING (auth.uid() = user_id);
```

## Các File Thay Đổi

1. ✅ `lib/Screen/danh_ba.dart` - Header mới với "< Danh Sách"
2. ✅ `lib/Screen/danh_sach_lien_lac.dart` - Hierarchical list structure
3. ✅ `lib/Models/contact_list.dart` - Extended model với parentId, isRoot, lastSyncedAt

## UI/UX Improvements

- **Visual hierarchy**: Indentation + icon size khác biệt
- **Color coding**: Primary (root), Secondary (sync), Tertiary (local)
- **Interactive feedback**: Expand/collapse animation
- **Time-relative sync**: "3 giờ trước" thay vì timestamp
- **Responsive**: TextButton trong leading width 140px

---
*Last updated: 26/11/2025*
