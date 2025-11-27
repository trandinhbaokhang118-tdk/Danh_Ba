import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../theme_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// AuthPage: Màn hình đăng nhập Supabase - gọn gàng, vừa đủ không scroll

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  bool _login = true;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;
  int _passwordScore = 0;

  String _authMethod = 'email';
  bool _otpSent = false;

  void _evaluatePassword(String value) {
    int score = 0;
    if (value.length >= 6) score++;
    if (value.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(value)) score++;
    if (RegExp(r'[0-9]|[^A-Za-z0-9]').hasMatch(value)) score++;
    setState(() => _passwordScore = score);
  }

  Color _passwordColor() {
    switch (_passwordScore) {
      case 0:
        return Colors.redAccent;
      case 1:
        return Colors.orangeAccent;
      case 2:
        return Colors.amber;
      case 3:
        return Colors.lightGreen;
      default:
        return Colors.green;
    }
  }

  String _passwordLabel() {
    switch (_passwordScore) {
      case 0:
        return 'Yếu';
      case 1:
        return 'Trung bình';
      case 2:
        return 'Khá';
      case 3:
        return 'Mạnh';
      default:
        return 'Rất mạnh';
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _fullName.dispose();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  bool _isValidEmail(String v) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+').hasMatch(v);
  }

  Future<void> _submit() async {
    final supabase = Supabase.instance.client;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_authMethod == 'phone') {
        await _handlePhoneAuth();
        return;
      }

      if (_login) {
        await supabase.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text.trim(),
        );
      } else {
        await supabase.auth.signUp(
          email: _email.text.trim(),
          password: _password.text.trim(),
          data: {'full_name': _fullName.text.trim()},
          emailRedirectTo: kIsWeb
              ? Uri.base.replace(path: '/').toString()
              : null,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Đăng ký thành công. Kiểm tra email nếu cần xác thực.',
              ),
            ),
          );
        }
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Lỗi: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handlePhoneAuth() async {
    final supabase = Supabase.instance.client;

    if (!_otpSent) {
      String phoneNumber = _phone.text.trim();
      if (phoneNumber.startsWith('0')) {
        phoneNumber = '+84${phoneNumber.substring(1)}';
      } else if (!phoneNumber.startsWith('+')) {
        phoneNumber = '+84$phoneNumber';
      }

      await supabase.auth.signInWithOtp(phone: phoneNumber);

      setState(() {
        _otpSent = true;
        _busy = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mã OTP đã gửi đến $phoneNumber'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      String phoneNumber = _phone.text.trim();
      if (phoneNumber.startsWith('0')) {
        phoneNumber = '+84${phoneNumber.substring(1)}';
      } else if (!phoneNumber.startsWith('+')) {
        phoneNumber = '+84$phoneNumber';
      }

      await supabase.auth.verifyOTP(
        type: OtpType.sms,
        phone: phoneNumber,
        token: _otp.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng nhập thành công!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _error = 'Nhập email hợp lệ để khôi phục mật khẩu');
      return;
    }
    try {
      setState(() {
        _busy = true;
        _error = null;
      });
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? Uri.base.toString() : null,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email đặt lại mật khẩu đã gửi.')),
        );
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Lỗi: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeController.instance.isDark;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 820;
          final cardWidth = wide ? 480.0 : 420.0;

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF0F172A), const Color(0xFF1E3A8A)]
                    : [const Color(0xFFE0F2FE), const Color(0xFFBFDBFE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: cardWidth),
                  child: _buildCard(context, wide, isDark),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(BuildContext context, bool wide, bool isDark) {
    return Card(
      elevation: 12,
      shadowColor: Colors.black26,
      surfaceTintColor: isDark ? Colors.blueGrey : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header gọn
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF334155)]
                      : [const Color(0xFF3B82F6), const Color(0xFF6366F1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.contacts, color: Colors.white, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Danh Bạ',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                        ),
                      ),
                      IconButton(
                        tooltip: isDark ? 'Chế độ sáng' : 'Chế độ tối',
                        icon: Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => ThemeController.instance.toggle()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _login ? 'Đăng nhập' : 'Tạo tài khoản',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildModeToggle(),
                ],
              ),
            ),
            // Content form
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildAuthMethodSelector(),
                    const SizedBox(height: 12),

                    if (_authMethod == 'email')
                      ..._buildEmailForm()
                    else
                      ..._buildPhoneForm(),

                    const SizedBox(height: 10),
                    _buildDivider(),
                    const SizedBox(height: 10),
                    _buildOAuthButtons(),
                    // Error
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.redAccent.withOpacity(0.5),
                            ),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade700,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    color: Colors.red.shade800,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                iconSize: 16,
                                color: Colors.red.shade700,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => setState(() => _error = null),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthMethodSelector() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() {
                _authMethod = 'email';
                _otpSent = false;
                _error = null;
              }),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _authMethod == 'email'
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.email_outlined,
                      size: 18,
                      color: _authMethod == 'email'
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Email',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _authMethod == 'email'
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: InkWell(
              onTap: () => setState(() {
                _authMethod = 'phone';
                _otpSent = false;
                _error = null;
              }),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _authMethod == 'phone'
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.phone_android,
                      size: 18,
                      color: _authMethod == 'phone'
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Số ĐT',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _authMethod == 'phone'
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildEmailForm() {
    return [
      if (!_login)
        Column(
          children: [
            TextFormField(
              controller: _fullName,
              decoration: const InputDecoration(
                labelText: 'Họ và tên',
                prefixIcon: Icon(Icons.person_outline, size: 20),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 14,
                ),
              ),
              validator: (v) => _login || (v != null && v.trim().isNotEmpty)
                  ? null
                  : 'Nhập họ tên',
            ),
            const SizedBox(height: 10),
          ],
        ),
      TextFormField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        decoration: const InputDecoration(
          labelText: 'Email',
          prefixIcon: Icon(Icons.alternate_email, size: 20),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Nhập email';
          if (!_isValidEmail(v.trim())) return 'Email không hợp lệ';
          return null;
        },
      ),
      const SizedBox(height: 10),
      TextFormField(
        controller: _password,
        obscureText: !_showPassword,
        onChanged: _evaluatePassword,
        autofillHints: const [AutofillHints.password],
        decoration: InputDecoration(
          labelText: 'Mật khẩu',
          prefixIcon: const Icon(Icons.lock_outline, size: 20),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 14,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _showPassword ? Icons.visibility_off : Icons.visibility,
              size: 20,
            ),
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Nhập mật khẩu';
          if (v.length < 6) return 'Ít nhất 6 ký tự';
          return null;
        },
      ),
      const SizedBox(height: 8),
      _buildPasswordStrengthBar(),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _busy ? null : _forgotPassword,
            child: const Text('Quên mật khẩu?', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
      const SizedBox(height: 6),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _busy ? null : _submit,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  _login ? 'Đăng nhập' : 'Tạo tài khoản',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    ];
  }

  List<Widget> _buildPhoneForm() {
    return [
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        enabled: !_otpSent,
        decoration: const InputDecoration(
          labelText: 'Số điện thoại',
          prefixIcon: Icon(Icons.phone, size: 20),
          hintText: '0901234567',
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Nhập số điện thoại';
          final cleaned = v.replaceAll(RegExp(r'\s+'), '');
          if (!RegExp(r'^(0|\+84)[0-9]{9}$').hasMatch(cleaned)) {
            return 'Số điện thoại không hợp lệ';
          }
          return null;
        },
      ),
      const SizedBox(height: 10),

      if (_otpSent) ...[
        TextFormField(
          controller: _otp,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: 'Mã OTP',
            prefixIcon: Icon(Icons.security, size: 20),
            hintText: '123456',
            contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Nhập mã OTP';
            if (v.trim().length != 6) return 'OTP phải có 6 số';
            return null;
          },
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          icon: const Icon(Icons.refresh, size: 18),
          onPressed: _busy
              ? null
              : () => setState(() {
                  _otpSent = false;
                  _otp.clear();
                }),
          label: const Text('Gửi lại OTP', style: TextStyle(fontSize: 13)),
        ),
      ],

      const SizedBox(height: 6),
      ElevatedButton(
        onPressed: _busy ? null : _submit,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                _otpSent ? 'Xác thực OTP' : 'Gửi mã OTP',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    ];
  }

  Widget _buildModeToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: _login ? null : () => setState(() => _login = true),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _login ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'Đăng nhập',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _login ? Colors.blueGrey.shade800 : Colors.white70,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: !_login ? null : () => setState(() => _login = false),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: !_login ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'Đăng ký',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: !_login
                          ? Colors.blueGrey.shade800
                          : Colors.white70,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStrengthBar() {
    return Row(
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 6,
            decoration: BoxDecoration(
              color: _passwordColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (_passwordScore + 1) / 5,
              child: Container(
                decoration: BoxDecoration(
                  color: _passwordColor(),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _passwordColor().withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _passwordLabel(),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: _passwordColor(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(thickness: 1, endIndent: 10)),
        Text(
          'HOẶC',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 11),
        ),
        const Expanded(child: Divider(thickness: 1, indent: 10)),
      ],
    );
  }

  Widget _buildOAuthButtons() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _busy ? null : () => _oauthSignIn('google'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.g_mobiledata_rounded,
              size: 24,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'Tiếp tục với Google',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _oauthSignIn(String provider) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final supabase = Supabase.instance.client;
      await supabase.auth.signInWithOAuth(
        OAuthProvider.values.firstWhere((p) => p.name == provider),
        redirectTo: kIsWeb ? Uri.base.toString() : null,
      );
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'OAuth lỗi: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
