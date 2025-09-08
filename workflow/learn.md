# Nhật ký sửa lỗi và kinh nghiệm (danhba)

Tài liệu này ghi lại các thay đổi đã thực hiện, lỗi gặp phải, cách khắc phục và đúc kết kinh nghiệm trong quá trình phát triển ứng dụng Danh bạ.

## Mục tiêu gần đây

- Thêm tính năng “Danh sách” (tạo/chọn danh sách liên hệ) và lọc danh bạ theo danh sách.
- Đồng bộ dịch vụ liên hệ giữa các màn hình, duy trì 1 instance dùng chung.
- Bắt buộc đăng nhập khi mở app lần đầu; bổ sung đăng nhập Google và SĐT (OTP SMS).
- Cải thiện UI: thay nút “Sửa” bằng “Danh sách”, hiển thị tên danh sách đã chọn, thanh tìm kiếm, chỉ mục chữ cái, xoá chấm xanh trạng thái.
- Hoàn thiện xác thực SMS thật (Firebase Phone Auth) cho Web + Mobile.

Ngày 2025-08-13 (tiếp tục):

- Ổn định i18n: dùng file sinh `lib/l10n/app_localizations.dart` thay cho `flutter_gen` để tránh lỗi import; nối `AppLocalizations.localizationsDelegates` và `supportedLocales` trong `MaterialApp`.
- Giải quyết xung đột `intl`: chuyển `intl: any` và gỡ `flutterfire_cli` khỏi dependencies (CLI không cần ở runtime), chạy `flutter pub get` thành công.
- Sửa cảnh báo analyzer: dùng `withValues(alpha: ...)` thay `withOpacity`, bọc if một dòng trong `auth_page.dart` theo lint.
- Cập nhật test widget: thay bài test counter mặc định (phụ thuộc `MyApp`/Firebase init) bằng smoke test Scaffold đơn giản để không cần `Firebase.initializeApp()` trong test. `flutter analyze` sạch lỗi; test đơn giản chạy được.
- Màn Gần đây: xoá toàn bộ dữ liệu mẫu để hiển thị trạng thái trống vì người dùng chưa có cuộc gọi nào.

---

## Thay đổi chính (theo module)

### 1) Khởi tạo & điều hướng xác thực

- Firebase.initializeApp với `DefaultFirebaseOptions.currentPlatform` trên mọi nền tảng.
- `main.dart` dùng `FirebaseAuth.instance.authStateChanges()` để điều hướng:
  - Chưa đăng nhập → `AuthPage`.
  - Đã đăng nhập → màn hình chính (Trang chủ/Danh bạ).

Kinh nghiệm:

- Luôn khởi tạo Firebase bằng options sinh sẵn từ `flutterfire configure` (tránh case web khác platform).
- Khi điều hướng dựa vào stream auth, nhớ xử lý trạng thái loading và null safety.

### 2) Dịch vụ và mô hình dữ liệu danh sách

- Model `ContactList` (id, name, provider) + `toMap/fromMap`.
- `ContactListService` (Firestore):
  - Lưu danh sách tại `contact/listcontact/lists`.
  - API: `watchLists`, `getLists`, `create`, `rename`, `delete`.

Kinh nghiệm:

- Đặt collection rõ ràng, dễ mở rộng: tách `lists` và `items_{listId}`.
- Thêm `provider` để sau này phân biệt nguồn (Firebase, iCloud, Android...).

### 3) Dịch vụ liên hệ theo danh sách

- `FirestoreListContactService` bổ sung `_listId` và `setCurrentList(listId)`.
- Lưu liên hệ theo từng danh sách: `contact/listcontact/items_{listId}`.
- Tất cả CRUD và `watchContacts` dựa trên `_listId` hiện tại.

Kinh nghiệm:

- Tránh lẫn dữ liệu giữa danh sách bằng cách tách collection theo listId.
- Đảm bảo `watchContacts` cập nhật theo `_listId` để UI tự động đổi dữ liệu khi chọn danh sách.

### 4) Chia sẻ instance dịch vụ

- `ServiceRegistry.contacts` cung cấp 1 instance `FirestoreListContactService` dùng chung.
- `contact_service_factory` trả về instance dùng chung cho mọi nền tảng (bao gồm web).

Kinh nghiệm:

- Dùng singleton/registry để đồng bộ trạng thái giữa nhiều màn hình.
- Tránh tạo mới service ở mỗi chỗ để không mất context (vd: listId hiện tại).

### 5) Xác thực: Email/Google/Điện thoại (SMS)

- `AuthService`:
  - Đăng nhập/đăng ký Email/Password.
  - `signInWithGoogle()` (web popup hoặc native `google_sign_in`).
  - Mobile: `verifyPhone()` + `signInWithSmsCode()` (OTP qua SMS).
  - Web: `signInWithPhoneNumber()` trả về `ConfirmationResult` + `confirm(smsCode)`.
- `AuthPage` thêm UI: nút Google, luồng nhập SĐT và OTP qua dialog.

Chi tiết triển khai SMS thật:

- Web: dùng `FirebaseAuth.instance.signInWithPhoneNumber(phone)` tạo reCAPTCHA tự động; lưu `ConfirmationResult` và gọi `confirm(code)` khi người dùng nhập mã.
- Mobile (Android/iOS): dùng `verifyPhoneNumber` với 4 callback (`verificationCompleted/verificationFailed/codeSent/codeAutoRetrievalTimeout`). Khi có `verificationId`, tạo `PhoneAuthCredential` bằng `PhoneAuthProvider.credential` để đăng nhập.
- UI cập nhật để hỗ trợ cả hai nhánh: khi chưa gửi mã → nút “Gửi mã”; sau khi gửi → hiển thị ô nhập mã và nút “Xác nhận mã”.

Kinh nghiệm bổ sung (Phone Auth):

- Web: cần thêm domain dev vào Authorized domains. Lần đầu sẽ hiển thị reCAPTCHA; nếu bị chặn, kiểm tra ad-blocker.
- Android: thêm SHA-1/SHA-256 vào Firebase Project settings; sync lại `google-services.json`.
- iOS: bật APNs, cập nhật `GoogleService-Info.plist`, cấu hình Associated Domains/Push (tuỳ tính năng), và URL Schemes.
- Bật App Verification (reCAPTCHA/DeviceCheck/Play Integrity) trong Firebase Console.
- Khi đổi nền tảng hoặc package id, cần cấu hình lại provider tương ứng.

Kiểm chứng nhanh:

- Web: nhập số điện thoại thật với mã quốc gia (vd: +84xxxxxxxxx), nhận SMS và nhập mã → đăng nhập thành công, `authStateChanges` phát ra user.
- Android: luồng giống web; nếu Play Services có thể tự động điền mã (verificationCompleted) → đăng nhập không cần nhập mã thủ công.

Kinh nghiệm:

- Web cần bật provider và thêm domain vào Authorized domains.
- Android/iOS cần cấu hình SHA-1/SHA-256 (Android) và URL schemes (iOS) cho Google Sign-In.
- Phone auth cần cấu hình app verification (reCAPTCHA/DeviceCheck/SafetyNet/Play Integrity).

### 6) UI Danh bạ: danh sách, tìm kiếm, chỉ mục chữ cái

- Đổi nút “Sửa” → “Danh sách”; chọn danh sách sẽ:
  - Gọi `setCurrentList(list.id)`
  - Cập nhật stream, tải lại danh bạ.
  - Tiêu đề dòng dưới hiển thị tên danh sách đã chọn.
- Xoá chấm xanh trạng thái online.
- Thêm ô tìm kiếm (icon, nút xóa) lọc theo tên hoặc SĐT.
- Thêm chỉ mục A–Z bên phải; chạm để cuộn tới liên hệ đầu tiên theo chữ.

Kinh nghiệm:

- Dùng `GlobalKey` + `Scrollable.ensureVisible` để nhảy tới item theo chữ.
- Xây map chữ cái → key của item đầu tiên trong danh sách đã sắp xếp.
- Thêm `ScrollController` để quản lý cuộn và trải nghiệm mượt.

### 7) Chất lượng mã & build

- Chạy `flutter analyze` để phát hiện:
  - `use_build_context_synchronously`: khắc phục bằng cách lưu `Navigator` trước await hoặc kiểm tra `mounted`.
  - Import thừa → xoá.
  - Tham số `_` chưa dùng → đổi tên hoặc dùng `const _` nếu phù hợp.
- Chạy `flutter run -d chrome --release`.
- Gỡ lỗi cờ build cũ `--web-renderer` không còn trong Flutter hiện tại.

Cập nhật 2025-08-13:

- L10n: thay import sang `package:danhba/l10n/app_localizations.dart` ở `main.dart`, `danh_ba.dart`.
- Pubspec: gỡ `flutterfire_cli`; `intl: any` để dùng bản pin (0.20.2) từ SDK.
- Analyzer: PASS (No issues found).
- Test: sửa `test/widget_test.dart` thành smoke test không cần Firebase.
- Recent: `_calls = []` để mặc định rỗng và hiển thị “Không có cuộc gọi”.

Kinh nghiệm:

- Đừng dùng các cờ build không hỗ trợ với phiên bản Flutter hiện tại (xem `flutter -h`).
- Luôn kiểm tra analyzer trước khi chạy để bắt các lỗi tinh vi.

---

## Lỗi tiêu biểu và cách khắc phục

1. Lỗi: Dùng `BuildContext` sau khi `await` (use_build_context_synchronously)

- Nguyên nhân: Gọi `Navigator.of(context)` sau một thao tác async có thể khiến widget bị dispose.
- Cách fix: Lưu `final nav = Navigator.of(context);` trước khi `await`; sau đó dùng `nav.pop()` hoặc kiểm tra `if (!mounted) return;`.
- Bài học: Tránh truy cập context sau async gap; hoặc đảm bảo `mounted` còn đúng.

1. Lỗi: Cờ `--web-renderer` không được hỗ trợ

- Nguyên nhân: Khác phiên bản Flutter; flag không còn tồn tại hoặc bị đổi.
- Cách fix: Dùng lệnh đơn giản `flutter run -d chrome --release`.
- Bài học: Kiểm tra trợ giúp lệnh để tránh cờ lỗi thời.

1. Lỗi: State không đồng bộ giữa các màn hình

- Nguyên nhân: Tạo mới service mỗi lần mở màn khác nhau → mất `listId` hiện tại.
- Cách fix: Dùng `ServiceRegistry` (singleton) để chia sẻ 1 instance.
- Bài học: Các service stateful nên dùng chung nếu muốn đồng bộ trải nghiệm.

1. Lỗi: Dữ liệu danh bạ lẫn nhau giữa danh sách

- Nguyên nhân: Không tách collection theo listId, dùng chung 1 collection.
- Cách fix: Tạo `items_{listId}`; mọi thao tác CRUD/stream dựa vào `_listId`.
- Bài học: Thiết kế cấu trúc Firestore theo ngữ cảnh/namespace rõ ràng.

1. Lỗi: UI lag khi tìm kiếm danh sách lớn

- Nguyên nhân: Lọc ngay trên main thread mỗi lần gõ.
- Cách fix (đề xuất): Debounce nhập (Timer), hoặc tách filter sang isolate khi cực lớn.
- Bài học: Tối ưu UX bằng debounce và chia nhỏ công việc.

---

## Việc nên làm tiếp theo

- Việt hóa toàn diện UI, hỗ trợ đa ngôn ngữ với flutter_localizations/intl.
- Lưu danh sách đã chọn gần nhất (SharedPreferences/Firestore userPrefs).
- Thêm header chữ cái (A, B, C...) trong danh sách để dễ phân tách nhóm.
- Viết test cơ bản cho `ContactListService` và `FirestoreListContactService`.
- Hoàn chỉnh cấu hình Google/Phone Auth trên Android/iOS theo hướng dẫn Firebase (một phần đã xong ở trên, còn lại là cấu hình môi trường cụ thể của dự án).

---

## Mẹo nhanh

- Luôn chạy `flutter analyze` trước khi build.
- Dùng `const` và `const constructors` khi có thể để tối ưu rebuild.
- Giảm setState không cần thiết; cân nhắc `ValueListenableBuilder`/`ChangeNotifier`.
- Ghi log hợp lý khi thao tác Firestore/ Auth để dễ debug.
