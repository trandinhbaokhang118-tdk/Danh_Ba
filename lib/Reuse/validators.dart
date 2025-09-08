/// Tiện ích kiểm tra và chuẩn hoá số điện thoại/email cho Việt Nam.
class ViValidators {
  ViValidators._();

  /// Loại bỏ mọi ký tự không phải số.
  static String digitsOnly(String input) => input.replaceAll(RegExp(r'\D'), '');

  /// Kiểm tra số điện thoại Việt Nam dạng nội địa: bắt đầu bằng 0, 10–11 chữ số.
  /// Ví dụ hợp lệ: 0901234567, 037-123-4567, 0283 123 4567
  static bool isVietnamLocalPhone(String input) {
    final d = digitsOnly(input);
    if (d.isEmpty || !d.startsWith('0')) return false;
    return d.length == 10 || d.length == 11;
  }

  /// Trả về thông báo lỗi tiếng Việt nếu không hợp lệ, ngược lại trả về null.
  static String? phoneErrorVi(String input) {
    if (input.trim().isEmpty) return 'Nhập số điện thoại';
    if (!isVietnamLocalPhone(input)) {
      return 'Số điện thoại không hợp lệ (bắt đầu bằng 0 và có 10–11 chữ số)';
    }
    return null;
  }

  /// Chuẩn hoá số điện thoại Việt Nam về E.164 để dùng với Firebase: +84xxxxxxxxx
  /// Chấp nhận cả dạng +84..., 0..., có thể chứa dấu cách, chấm, gạch.
  /// Ném [FormatException] nếu không hợp lệ.
  static String toE164Vi(String input) {
    final raw = input.trim();
    if (raw.startsWith('+')) {
      // Đã là E.164, kiểm tra sơ bộ độ dài tối thiểu.
      final d = digitsOnly(raw);
      if (d.length < 8) {
        throw const FormatException('SĐT E.164 quá ngắn');
      }
      return '+$d';
    }
    final d = digitsOnly(raw);
    if (!isVietnamLocalPhone(d)) {
      throw const FormatException(
        'Số điện thoại không hợp lệ (bắt đầu bằng 0 và có 10–11 chữ số)',
      );
    }
    // Bỏ số 0 đầu và thêm +84
    final noLeadingZero = d.substring(1);
    return '+84$noLeadingZero';
  }

  /// Kiểm tra email với regex đơn giản (đủ dùng thực tế, không quá nghiêm ngặt RFC).
  static bool isValidEmail(String input) {
    final email = input.trim();
    final re = RegExp(
      r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
      caseSensitive: false,
    );
    return re.hasMatch(email);
  }

  static String? emailErrorVi(String input) {
    if (input.trim().isEmpty) return 'Nhập email';
    if (!isValidEmail(input)) return 'Email không hợp lệ';
    return null;
  }
}
