# 🔐 Hướng dẫn nhanh: Đăng nhập Google và Số điện thoại

## Tính năng đã thêm

Ứng dụng Danh Bạ giờ hỗ trợ **3 phương thức đăng nhập**:

1. ✉️ **Email + Password** (Đã có sẵn)
2. 🔵 **Google OAuth** (Mới)
3. 📱 **Số điện thoại + OTP** (Mới)

---

## 🚀 Cách sử dụng

### Đăng nhập bằng Google

1. Mở app → Màn hình đăng nhập
2. Click nút **"Tiếp tục với Google"**
3. Chọn tài khoản Google
4. ✅ Xong!

### Đăng nhập bằng Số điện thoại

1. Mở app → Màn hình đăng nhập
2. Chọn tab **"Số ĐT"**
3. Nhập số điện thoại (VD: `0901234567`)
4. Click **"Gửi mã OTP"**
5. Nhập mã 6 số nhận được qua SMS
6. Click **"Xác thực OTP"**
7. ✅ Xong!

---

## ⚙️ Cấu hình Supabase (Bắt buộc)

### 1. Cấu hình Google OAuth

```bash
# Truy cập Supabase Dashboard
https://app.supabase.com/project/<YOUR_PROJECT>/auth/providers

# Bật Google Provider
1. Click vào "Google"
2. Bật toggle "Enable"
3. Điền Client ID và Client Secret từ Google Cloud Console
4. Thêm redirect URI: https://<project-ref>.supabase.co/auth/v1/callback
5. Save
```

**Lấy Google Client ID/Secret:**

- Vào [Google Cloud Console](https://console.cloud.google.com/)
- Tạo OAuth 2.0 Client ID (Web application)
- Copy Client ID và Client Secret

### 2. Cấu hình Phone Authentication

```bash
# Bật Phone Provider trong Supabase
1. Vào Auth → Providers → Phone
2. Bật toggle "Enable"
3. Chọn SMS Provider (Twilio/MessageBird/Vonage)
4. Điền credentials từ SMS provider
5. Save
```

**Test Mode (Development):**

- Bật "Test OTP" trong Settings
- Dùng mã test: `123456`
- ⚠️ Không dùng trong production!

---

## 📱 Demo UI

### Giao diện mới

```
┌─────────────────────────────────┐
│      Danh Bạ 📇        🌙      │
│  Đăng nhập để truy cập...      │
│                                 │
│  ┌───────────┬───────────┐     │
│  │  Email    │  Số ĐT    │     │  ← Tab selector
│  └───────────┴───────────┘     │
│                                 │
│  📧 Email                       │
│  🔒 Mật khẩu                    │
│                                 │
│  [ Đăng nhập ]                  │
│                                 │
│  ──────── HOẶC ────────        │
│                                 │
│  [ 🔵 Tiếp tục với Google ]    │
│  [ 💻 Tiếp tục với GitHub ]    │
└─────────────────────────────────┘
```

Khi chọn **"Số ĐT"**:

```
┌─────────────────────────────────┐
│  ┌───────────┬───────────┐     │
│  │  Email    │  Số ĐT ✓  │     │
│  └───────────┴───────────┘     │
│                                 │
│  📱 Số điện thoại               │
│     0901234567                  │
│                                 │
│  🔐 Mã OTP (sau khi gửi)        │
│     123456                      │
│                                 │
│  [ Gửi mã OTP / Xác thực ]     │
└─────────────────────────────────┘
```

---

## 🔧 Code thay đổi

### File: `lib/Screen/auth_page.dart`

**Thêm:**

- Tab selector (Email/Phone)
- Form nhập số điện thoại + OTP
- Logic gửi/verify OTP
- Chuẩn hóa số điện thoại VN sang E.164 (`+84...`)

**Key Functions:**

```dart
Future<void> _handlePhoneAuth() async {
  if (!_otpSent) {
    // Gửi OTP
    await supabase.auth.signInWithOtp(phone: phoneNumber);
  } else {
    // Verify OTP
    await supabase.auth.verifyOTP(
      type: OtpType.sms,
      phone: phoneNumber,
      token: _otp.text.trim(),
    );
  }
}
```

---

## 📋 Checklist Deploy

- [ ] Cấu hình Google OAuth trong Supabase
- [ ] Cấu hình SMS Provider (Twilio/MessageBird)
- [ ] Test đăng nhập Google
- [ ] Test gửi/nhận SMS OTP
- [ ] Tắt Test OTP mode khi production
- [ ] Monitor usage và chi phí SMS

---

## 🐛 Troubleshooting

**Không nhận được SMS?**

- Kiểm tra số điện thoại format: `+84xxxxxxxxx`
- Kiểm tra SMS provider credentials
- Xem logs trong Supabase Dashboard

**Google OAuth lỗi "Invalid redirect URI"?**

- Kiểm tra redirect URI trong Google Cloud Console
- Phải match chính xác: `https://<ref>.supabase.co/auth/v1/callback`

---

## 📚 Docs đầy đủ

Xem file `PHONE_AUTH_SETUP.md` để biết chi tiết về:

- Cấu hình từng SMS provider
- Pricing và billing
- Best practices
- Security considerations

---

Chúc bạn deploy thành công! 🎉
