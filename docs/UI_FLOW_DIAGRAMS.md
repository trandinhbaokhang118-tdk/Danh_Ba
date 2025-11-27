# 🎨 UI Flow Diagrams

## Authentication Screen Layout

```
╔════════════════════════════════════════════════════╗
║          🌟 Danh Bạ - Authentication             🌙║
╠════════════════════════════════════════════════════╣
║                                                    ║
║  ┌────────────────┬────────────────┐              ║
║  │   ✉️ Email     │  📱 Số ĐT      │  ← Tab       ║
║  └────────────────┴────────────────┘              ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │ 📧 Email                                 │     ║
║  │    user@example.com                      │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │ 🔒 Mật khẩu                          👁   │     ║
║  │    ••••••••                               │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  [██████████░░░░] Mạnh                           ║
║                                                    ║
║  Đăng ký          Quên mật khẩu?                  ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │          🚀 Đăng nhập                    │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  ───────────────── HOẶC ─────────────────        ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │  🔵  Tiếp tục với Google                 │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │  💻  Tiếp tục với GitHub                 │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
╚════════════════════════════════════════════════════╝
```

## Phone Auth Screen (Tab "Số ĐT")

### Step 1: Enter Phone Number

```
╔════════════════════════════════════════════════════╗
║  ┌────────────────┬────────────────┐              ║
║  │   ✉️ Email     │  📱 Số ĐT ✓    │              ║
║  └────────────────┴────────────────┘              ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │ 📱 Số điện thoại                         │     ║
║  │    0901234567                             │     ║
║  │    Nhập số điện thoại Việt Nam           │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │          📤 Gửi mã OTP                   │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  ───────────────── HOẶC ─────────────────        ║
║  [ Google ] [ GitHub ]                             ║
╚════════════════════════════════════════════════════╝
```

### Step 2: Enter OTP Code

```
╔════════════════════════════════════════════════════╗
║  ┌────────────────┬────────────────┐              ║
║  │   ✉️ Email     │  📱 Số ĐT ✓    │              ║
║  └────────────────┴────────────────┘              ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │ 📱 Số điện thoại (disabled)              │     ║
║  │    0901234567                             │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │ 🔐 Mã OTP                                │     ║
║  │    123456                                 │     ║
║  │    Nhập mã 6 số nhận được qua SMS        │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  🔄 Gửi lại mã OTP                                ║
║                                                    ║
║  ┌──────────────────────────────────────────┐     ║
║  │          ✅ Xác thực OTP                 │     ║
║  └──────────────────────────────────────────┘     ║
║                                                    ║
║  ───────────────── HOẶC ─────────────────        ║
║  [ Google ] [ GitHub ]                             ║
╚════════════════════════════════════════════════════╝
```

## Authentication Flow Diagram

### Email Authentication Flow

```
┌─────────────┐
│   User      │
└──────┬──────┘
       │
       ▼
┌─────────────────┐
│ Enter Email     │
│ Enter Password  │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Click "Đăng     │
│ nhập"           │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Supabase        │
│ signInWith      │
│ Password()      │
└──────┬──────────┘
       │
       ├─── Success ──► ┌──────────────┐
       │                │ Dashboard    │
       │                │ Screen       │
       │                └──────────────┘
       │
       └─── Error ────► ┌──────────────┐
                        │ Show Error   │
                        │ Message      │
                        └──────────────┘
```

### Phone Authentication Flow

```
┌─────────────┐
│   User      │
└──────┬──────┘
       │
       ▼
┌─────────────────┐
│ Switch to       │
│ "Số ĐT" Tab     │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Enter Phone     │
│ 0901234567      │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Click "Gửi mã   │
│ OTP"            │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Normalize to    │
│ +84901234567    │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Supabase        │
│ signInWithOtp() │
└──────┬──────────┘
       │
       ├─── Success ──► ┌──────────────┐
       │                │ SMS Sent     │
       │                │ Show OTP     │
       │                │ Input Field  │
       │                └──────┬───────┘
       │                       │
       │                       ▼
       │                ┌──────────────┐
       │                │ User Enters  │
       │                │ OTP: 123456  │
       │                └──────┬───────┘
       │                       │
       │                       ▼
       │                ┌──────────────┐
       │                │ Click "Xác   │
       │                │ thực OTP"    │
       │                └──────┬───────┘
       │                       │
       │                       ▼
       │                ┌──────────────┐
       │                │ Supabase     │
       │                │ verifyOTP()  │
       │                └──────┬───────┘
       │                       │
       │                       ├─ Success ─► ┌────────────┐
       │                       │              │ Dashboard  │
       │                       │              └────────────┘
       │                       │
       │                       └─ Error ───► ┌────────────┐
       │                                      │ Show Error │
       │                                      └────────────┘
       │
       └─── Error ────► ┌──────────────┐
                        │ Show Error   │
                        │ Message      │
                        └──────────────┘
```

### Google OAuth Flow

```
┌─────────────┐
│   User      │
└──────┬──────┘
       │
       ▼
┌─────────────────┐
│ Click "Tiếp tục │
│ với Google"     │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Supabase        │
│ signInWithOAuth │
│ (google)        │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Redirect to     │
│ Google Sign In  │
│ Page            │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ User Selects    │
│ Google Account  │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ User Grants     │
│ Permissions     │
└──────┬──────────┘
       │
       ▼
┌─────────────────┐
│ Redirect back   │
│ to App with     │
│ Auth Token      │
└──────┬──────────┘
       │
       ├─── Success ──► ┌──────────────┐
       │                │ Dashboard    │
       │                │ Screen       │
       │                └──────────────┘
       │
       └─── Error ────► ┌──────────────┐
                        │ Show Error   │
                        │ Message      │
                        └──────────────┘
```

## State Diagram

```
┌──────────────────────────────────────────────────────┐
│                  Auth Screen State                   │
└──────────────────────────────────────────────────────┘

    ┌─────────────┐
    │   Initial   │
    │ _authMethod │
    │  = 'email'  │
    └──────┬──────┘
           │
           │ User clicks "Số ĐT" tab
           ▼
    ┌─────────────┐
    │ Phone Mode  │
    │ _authMethod │
    │  = 'phone'  │
    │ _otpSent    │
    │  = false    │
    └──────┬──────┘
           │
           │ User clicks "Gửi mã OTP"
           ▼
    ┌─────────────┐
    │  OTP Sent   │
    │ _otpSent    │
    │  = true     │
    │ Show OTP    │
    │ Input Field │
    └──────┬──────┘
           │
           │ User verifies OTP
           ▼
    ┌─────────────┐
    │Authenticated│
    │  Success!   │
    └─────────────┘

    ┌─────────────┐
    │ Error State │
    │ _error !=   │
    │ null        │
    │ Show red    │
    │ banner      │
    └─────────────┘
```

## Component Hierarchy

```
AuthPage (StatefulWidget)
│
├── Scaffold
│   │
│   └── LayoutBuilder
│       │
│       └── Container (Gradient Background)
│           │
│           └── Card
│               │
│               ├── Hero Header (Gradient)
│               │   ├── App Title
│               │   ├── Theme Toggle
│               │   └── Mode Toggle (Đăng nhập/Đăng ký)
│               │
│               └── Form Content
│                   │
│                   ├── Auth Method Selector (Email/Phone)
│                   │
│                   ├── Conditional Forms:
│                   │   │
│                   │   ├── Email Form
│                   │   │   ├── Full Name Field (if signup)
│                   │   │   ├── Email Field
│                   │   │   ├── Password Field
│                   │   │   ├── Password Strength Bar
│                   │   │   ├── Action Buttons
│                   │   │   └── Submit Button
│                   │   │
│                   │   └── Phone Form
│                   │       ├── Phone Number Field
│                   │       ├── OTP Field (if _otpSent)
│                   │       ├── Resend Button (if _otpSent)
│                   │       └── Submit Button
│                   │
│                   ├── Divider
│                   │
│                   ├── OAuth Buttons
│                   │   ├── Google Button
│                   │   └── GitHub Button
│                   │
│                   └── Error Banner (if _error != null)
```

## Data Flow

```
User Input → Controller → State Update → UI Rebuild

Example: Phone Auth

User types "0901234567"
    ↓
_phone.text = "0901234567"
    ↓
User clicks "Gửi mã OTP"
    ↓
_submit() called
    ↓
_handlePhoneAuth() called
    ↓
Normalize: "+84901234567"
    ↓
Supabase.auth.signInWithOtp()
    ↓
setState({ _otpSent: true, _busy: false })
    ↓
UI Rebuilds → Show OTP field
    ↓
User types "123456"
    ↓
_otp.text = "123456"
    ↓
User clicks "Xác thực OTP"
    ↓
_submit() called
    ↓
_handlePhoneAuth() called
    ↓
Supabase.auth.verifyOTP()
    ↓
Success → Navigator pushes Dashboard
```

---

## Color Scheme

```dart
// Light Mode
Background Gradient: [0xFFE0F2FE, 0xFFBFDBFE] (Light Blue)
Card: White with elevation
Header Gradient: [0xFF3B82F6, 0xFF6366F1] (Blue to Indigo)

// Dark Mode
Background Gradient: [0xFF0F172A, 0xFF1E3A8A] (Dark Blue)
Card: Dark with surfaceTint
Header Gradient: [0xFF1E293B, 0xFF334155] (Dark Slate)

// Accent Colors
Primary Button: Theme primary color
OAuth Buttons: Outlined with border
Error Banner: Red with opacity background
Success Snackbar: Green
```

---

## Responsive Behavior

```
Screen Width > 820px (Desktop/Tablet)
├── Card width: 480px
├── Centered on screen
└── Large icons and text

Screen Width ≤ 820px (Mobile)
├── Card width: 420px
├── Smaller padding
└── Compact layout
```

---

Hy vọng diagrams này giúp bạn hiểu rõ hơn về cấu trúc và luồng hoạt động! 🎨
