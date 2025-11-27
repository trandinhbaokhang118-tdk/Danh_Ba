# 🧪 Hướng dẫn Test nhanh

## Test ngay trong 2 phút

### ✅ Test Phone Auth (Test Mode)

**Bước 1: Bật Test OTP trong Supabase**

```bash
1. Truy cập: https://app.supabase.com/project/<YOUR_PROJECT>/auth/providers
2. Click vào "Phone"
3. Scroll xuống "Phone OTP settings"
4. Bật toggle "Enable Phone OTP Test Mode"
5. Save changes
```

**Bước 2: Test trong app**

1. Hot reload app (r trong terminal)
2. Chọn tab **"Số ĐT"**
3. Nhập số: `0901234567` (hoặc bất kỳ số VN nào)
4. Click **"Gửi mã OTP"**
5. Nhập OTP: `123456` (mã test mặc định)
6. Click **"Xác thực OTP"**
7. ✅ Done! Bạn đã đăng nhập!

**Kiểm tra:**

- Vào Supabase Dashboard → Authentication → Users
- Bạn sẽ thấy user mới với phone number `+84901234567`

---

### ✅ Test Google OAuth (Nếu đã config)

**Bước 1: Đảm bảo đã cấu hình Google OAuth**

```bash
# Kiểm tra trong Supabase Dashboard:
1. Auth → Providers → Google
2. Toggle "Enable" phải ON
3. Client ID và Client Secret đã điền
4. Redirect URI đã add
```

**Bước 2: Test trong app**

1. Hot reload app
2. Scroll xuống phần "HOẶC"
3. Click nút **"Tiếp tục với Google"**
4. Chọn tài khoản Google (popup sẽ mở)
5. Allow permissions
6. ✅ Done! Tự động redirect về app và đăng nhập!

**Lưu ý:**

- Trên web: popup có thể bị block → Allow popups trong browser
- Trên mobile: sẽ mở browser để authenticate

---

### ✅ Test Email (Như cũ)

1. Chọn tab **"Email"**
2. Nhập email và password
3. Click **"Đăng nhập"** hoặc **"Tạo tài khoản"**
4. ✅ Done!

---

## 🎬 Video Demo Flow

### Phone Auth Flow (30 giây)

```
1. [Tab Email | Tab Số ĐT] → Click "Số ĐT"
   ↓
2. Nhập số: 0901234567
   ↓
3. Click "Gửi mã OTP"
   ↓
4. [Loading...] "Mã OTP đã gửi đến +84901234567" (Snackbar)
   ↓
5. Ô "Mã OTP" xuất hiện
   ↓
6. Nhập: 123456
   ↓
7. Click "Xác thực OTP"
   ↓
8. [Loading...] "Đăng nhập thành công!" (Snackbar)
   ↓
9. → Chuyển sang màn hình Danh Bạ ✅
```

### Google OAuth Flow (15 giây)

```
1. Click "Tiếp tục với Google"
   ↓
2. Popup Google Sign In
   ↓
3. Chọn tài khoản
   ↓
4. → Chuyển sang màn hình Danh Bạ ✅
```

---

## 🐛 Troubleshooting Test

### Phone Auth không hoạt động?

**Error: "Invalid phone number"**

```
✅ Solution: Dùng format số VN
   - 0901234567 ✅
   - +84901234567 ✅
   - 901234567 ❌ (thiếu số 0)
```

**Error: "Invalid OTP"**

```
✅ Solution: 
   1. Kiểm tra Test OTP đã bật chưa
   2. Dùng mã: 123456 (mã test mặc định)
   3. Nếu đã gửi OTP thật, check SMS trong điện thoại
```

**Không hiển thị ô OTP?**

```
✅ Solution:
   1. Kiểm tra console logs
   2. Đảm bảo "Gửi mã OTP" đã click và thành công
   3. Check state _otpSent = true
```

### Google OAuth không hoạt động?

**Error: "Invalid OAuth configuration"**

```
✅ Solution:
   1. Kiểm tra Google Provider đã Enable chưa
   2. Verify Client ID và Client Secret đã điền đúng
   3. Check redirect URI match chính xác
```

**Popup bị block?**

```
✅ Solution:
   1. Allow popups trong browser settings
   2. Click icon popup blocker trên address bar
   3. Allow popups cho domain Supabase
```

**Error: "Access blocked"**

```
✅ Solution:
   1. Kiểm tra OAuth consent screen đã cấu hình
   2. Add email test user nếu app đang Test mode
   3. Publish app nếu muốn public
```

---

## 📱 Test trên thiết bị thật

### Android/iOS

```bash
# Build và chạy trên device
flutter run -d <device_id>

# Hoặc build APK/IPA
flutter build apk --release
flutter build ios --release
```

**Phone Auth trên thiết bị:**

- Sẽ nhận SMS thật (nếu đã config SMS provider)
- Test mode vẫn hoạt động

**Google OAuth trên thiết bị:**

- Mở Google app hoặc browser
- Sign in tự nhiên hơn web

### Web

```bash
# Run web
flutter run -d chrome --web-renderer html

# Hoặc build web
flutter build web --release
```

**Lưu ý Web:**

- Popup blocker có thể block OAuth popup
- Phone SMS không hoạt động trên web → Dùng test mode
- Cần HTTPS trong production

---

## ✅ Test Checklist

### Development

- [ ] Phone Auth với Test OTP (123456)
- [ ] Google OAuth với test Google account
- [ ] Email auth vẫn hoạt động bình thường
- [ ] Error messages hiển thị đúng
- [ ] Loading states hoạt động
- [ ] UI responsive trên mobile và web

### Production (Trước khi deploy)

- [ ] Tắt Test OTP mode
- [ ] Cấu hình SMS provider thật
- [ ] Test phone auth với SMS thật
- [ ] Google OAuth với domain production
- [ ] Test trên nhiều devices/browsers
- [ ] Monitor logs trong Supabase
- [ ] Set up billing alerts

---

## 🎉 Khi nào biết test thành công?

### ✅ Phone Auth Success

```
1. Nhập số điện thoại → Click "Gửi mã OTP"
2. Thấy snackbar xanh: "Mã OTP đã gửi đến +84..."
3. Ô "Mã OTP" xuất hiện
4. Nhập OTP → Click "Xác thực"
5. Thấy snackbar xanh: "Đăng nhập thành công!"
6. App chuyển sang màn hình Danh Bạ
7. Supabase Dashboard có user mới với phone number
```

### ✅ Google OAuth Success

```
1. Click "Tiếp tục với Google"
2. Popup Google Sign In xuất hiện
3. Chọn account → Allow
4. App chuyển sang màn hình Danh Bạ
5. Supabase Dashboard có user mới với email từ Google
```

---

## 💡 Tips

1. **Dùng Chrome DevTools** để debug web
2. **Dùng Flutter DevTools** để debug app
3. **Xem Supabase logs** khi có lỗi OAuth/Phone
4. **Test Incognito mode** để tránh cache issues
5. **Clear app data** nếu có vấn đề persistent

---

Chúc bạn test thành công! 🚀

Có vấn đề gì, check file `PHONE_AUTH_SETUP.md` để troubleshoot chi tiết hơn.
