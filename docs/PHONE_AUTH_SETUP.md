# Hướng dẫn cấu hình đăng nhập bằng Google và Số điện thoại

## 📱 Tính năng mới

Ứng dụng Danh Bạ đã được nâng cấp với 2 phương thức đăng nhập nhanh:

1. **Đăng nhập bằng Google OAuth**
2. **Đăng nhập bằng Số điện thoại (OTP)**

---

## 🔧 Cấu hình Supabase

### 1. Bật Phone Authentication

1. Truy cập [Supabase Dashboard](https://app.supabase.com)
2. Chọn project của bạn
3. Vào **Authentication** → **Providers**
4. Tìm **Phone** và bật nó lên
5. Cấu hình SMS Provider (chọn 1 trong các provider sau):

#### Option A: Twilio (Khuyên dùng cho production)

```
- Đăng ký tài khoản Twilio: https://www.twilio.com/
- Lấy Account SID và Auth Token
- Mua số điện thoại Twilio (hỗ trợ SMS)
- Điền vào Supabase:
  * Twilio Account SID
  * Twilio Auth Token
  * Twilio Phone Number (số của bạn)
```

#### Option B: MessageBird

```
- Đăng ký MessageBird: https://www.messagebird.com/
- Lấy API Key
- Cấu hình Originator (tên hiển thị khi gửi SMS)
```

#### Option C: Vonage (Nexmo)

```
- Đăng ký Vonage: https://www.vonage.com/
- Lấy API Key và API Secret
- Mua số điện thoại ảo
```

#### Option D: Test Mode (Chỉ dùng cho development)

```
- Trong Supabase Dashboard, chọn "Test OTP"
- Cho phép nhập mã OTP test trong development
- Mã test mặc định: 123456
- ⚠️ KHÔNG dùng trong production!
```

### 2. Bật Google OAuth

1. Vào **Authentication** → **Providers** trong Supabase
2. Tìm **Google** và bật lên
3. Lấy Client ID và Client Secret từ Google Cloud Console:

#### Bước tạo Google OAuth Credentials

```bash
# Bước 1: Truy cập Google Cloud Console
https://console.cloud.google.com/

# Bước 2: Tạo/chọn project
- Chọn project hoặc tạo mới

# Bước 3: Bật Google+ API
- Vào "APIs & Services" → "Library"
- Tìm "Google+ API" và bật lên

# Bước 4: Tạo OAuth 2.0 Credentials
- Vào "APIs & Services" → "Credentials"
- Click "Create Credentials" → "OAuth 2.0 Client ID"
- Application type: Web application
- Name: Danh Ba App
- Authorized redirect URIs:
  * https://<YOUR_PROJECT_REF>.supabase.co/auth/v1/callback
  * http://localhost:3000/auth/v1/callback (cho development)

# Bước 5: Copy Client ID và Client Secret
- Paste vào Supabase Dashboard
```

4. Thêm Authorized redirect URIs:

```
https://<YOUR_PROJECT_REF>.supabase.co/auth/v1/callback
```

5. Save changes

---

## 🎨 Giao diện đăng nhập mới

### Tab selector

- **Email**: Đăng nhập bằng email/password truyền thống
- **Số ĐT**: Đăng nhập bằng số điện thoại + OTP

### Luồng đăng nhập Phone

1. Người dùng nhập số điện thoại (VD: `0901234567`)
2. Click "Gửi mã OTP"
3. Nhận SMS chứa mã 6 số
4. Nhập mã OTP vào ô
5. Click "Xác thực OTP"
6. ✅ Đăng nhập thành công!

### Luồng đăng nhập Google

1. Click nút "Tiếp tục với Google"
2. Popup/redirect đến Google Sign In
3. Chọn tài khoản Google
4. ✅ Đăng nhập thành công!

---

## 📝 Code Implementation

### File đã chỉnh sửa: `lib/Screen/auth_page.dart`

#### Thêm các controller mới

```dart
final _phone = TextEditingController(); // số điện thoại
final _otp = TextEditingController(); // mã OTP
String _authMethod = 'email'; // 'email' hoặc 'phone'
bool _otpSent = false; // đã gửi OTP chưa
```

#### Xử lý Phone Authentication

```dart
Future<void> _handlePhoneAuth() async {
  final supabase = Supabase.instance.client;
  
  if (!_otpSent) {
    // Bước 1: Gửi OTP
    String phoneNumber = _phone.text.trim();
    
    // Chuẩn hóa số điện thoại VN sang E.164 (+84...)
    if (phoneNumber.startsWith('0')) {
      phoneNumber = '+84${phoneNumber.substring(1)}';
    }
    
    await supabase.auth.signInWithOtp(phone: phoneNumber);
    setState(() => _otpSent = true);
  } else {
    // Bước 2: Xác thực OTP
    await supabase.auth.verifyOTP(
      type: OtpType.sms,
      phone: phoneNumber,
      token: _otp.text.trim(),
    );
  }
}
```

---

## 🧪 Testing

### Test Phone Auth (Development Mode)

1. Bật Test OTP trong Supabase Dashboard:

```
Authentication → Settings → Enable "Test OTP"
```

2. Sử dụng số điện thoại test:

```
Phone: +84901234567
OTP: 123456 (hoặc mã test bạn đặt)
```

### Test Google OAuth

1. Đảm bảo đã cấu hình redirect URI đúng
2. Click nút "Tiếp tục với Google"
3. Đăng nhập bằng tài khoản Google test
4. Kiểm tra user đã được tạo trong Supabase Dashboard

---

## 🚀 Deploy to Production

### Checklist trước khi deploy

- [ ] Tắt Test OTP mode
- [ ] Cấu hình SMS Provider thật (Twilio/MessageBird/Vonage)
- [ ] Thêm số điện thoại vào whitelist (nếu cần)
- [ ] Test gửi SMS thật
- [ ] Cấu hình Google OAuth với domain production
- [ ] Thêm production redirect URI
- [ ] Test end-to-end trên production environment

---

## 📊 Giám sát

### Theo dõi usage trong Supabase

1. **Authentication** → **Users**: Xem danh sách users
2. **Authentication** → **Logs**: Xem log đăng nhập/đăng ký
3. **Settings** → **Usage**: Kiểm tra số lượng SMS gửi, API calls

### Chi phí SMS

- Twilio: ~$0.0075/SMS (VN)
- MessageBird: ~€0.035/SMS (VN)
- Vonage: ~$0.0045/SMS (VN)

💡 **Tip**: Implement rate limiting để tránh spam OTP!

---

## 🛠️ Troubleshooting

### Phone Auth không hoạt động?

**Problem**: Không nhận được SMS OTP

**Solution**:

1. Kiểm tra SMS Provider đã cấu hình đúng chưa
2. Kiểm tra số điện thoại format: `+84xxxxxxxxx` (E.164)
3. Xem logs trong Supabase Dashboard
4. Kiểm tra billing/credits của SMS provider
5. Test với số điện thoại đã verify trong SMS provider

**Problem**: Lỗi "Phone number not authorized"

**Solution**:

1. Thêm số điện thoại vào whitelist trong Supabase
2. Hoặc upgrade plan để gửi đến mọi số

### Google OAuth không hoạt động?

**Problem**: Redirect loop hoặc "Invalid redirect URI"

**Solution**:

1. Kiểm tra Authorized redirect URIs trong Google Cloud Console
2. Phải có exact match: `https://<project-ref>.supabase.co/auth/v1/callback`
3. Clear browser cache và cookies
4. Thử Incognito mode

**Problem**: "Access blocked: This app's request is invalid"

**Solution**:

1. Đảm bảo đã bật Google+ API
2. Kiểm tra OAuth consent screen đã cấu hình
3. Add test users nếu app đang ở Test mode

---

## 📚 Tài liệu tham khảo

- [Supabase Phone Auth Docs](https://supabase.com/docs/guides/auth/phone-login)
- [Supabase Google OAuth](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [Twilio SMS Pricing](https://www.twilio.com/sms/pricing/vn)
- [Google OAuth 2.0 Setup](https://developers.google.com/identity/protocols/oauth2)

---

## 🎉 Kết luận

Bây giờ ứng dụng Danh Bạ của bạn đã hỗ trợ:

✅ Đăng nhập Email/Password  
✅ Đăng nhập Google OAuth  
✅ Đăng nhập Số điện thoại OTP  
✅ Đăng nhập GitHub OAuth (có sẵn)

Người dùng có thể chọn phương thức đăng nhập phù hợp nhất với họ! 🚀
