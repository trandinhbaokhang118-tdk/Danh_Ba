import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import '../Services/auth_service.dart';
import '../Reuse/validators.dart';
import '../Models/app_user.dart';
import '../theme_controller.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLogin = true;
  bool _busy = false;
  AppUser? _appUser;
  String? _error;
  String? _phoneVerId;
  ConfirmationResult? _webConfirmation; // for web phone auth

  String _viAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email không hợp lệ';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản';
      case 'wrong-password':
        return 'Mật khẩu không đúng';
      case 'email-already-in-use':
        return 'Email đã được sử dụng';
      case 'weak-password':
        return 'Mật khẩu quá yếu';
      case 'too-many-requests':
        return 'Quá nhiều yêu cầu. Vui lòng thử lại sau';
      case 'user-disabled':
        return 'Tài khoản đã bị vô hiệu hoá';
      case 'operation-not-allowed':
        return 'Phương thức đăng nhập chưa được bật';
      case 'invalid-credential':
        return 'Thông tin đăng nhập không hợp lệ';
      case 'network-request-failed':
        return 'Lỗi mạng. Kiểm tra kết nối Internet';
      case 'popup-blocked':
        return 'Trình duyệt đã chặn cửa sổ đăng nhập';
      case 'popup-closed-by-user':
        return 'Bạn đã đóng cửa sổ đăng nhập';
      case 'account-exists-with-different-credential':
        return 'Email đã liên kết với phương thức đăng nhập khác';
      case 'credential-already-in-use':
        return 'Thông tin đăng nhập đã được sử dụng';
      case 'invalid-verification-code':
        return 'Mã xác minh không hợp lệ';
      case 'invalid-verification-id':
        return 'Phiên xác minh không hợp lệ';
      case 'session-expired':
        return 'Phiên xác minh đã hết hạn';
      case 'captcha-check-failed':
        return 'Xác minh bảo mật thất bại';
      case 'quota-exceeded':
        return 'Đã vượt hạn mức SMS, thử lại sau';
      case 'missing-phone-number':
        return 'Thiếu số điện thoại';
      default:
        return e.message ?? 'Đăng nhập thất bại';
    }
  }

  String _viGenericError(Object e) {
    final s = e.toString();
    if (s.contains('Popup closed by user'))
      return 'Bạn đã đóng cửa sổ đăng nhập';
    if (s.contains('blocked')) return 'Trình duyệt đã chặn cửa sổ đăng nhập';
    if (s.contains('network')) return 'Lỗi mạng. Kiểm tra kết nối Internet';
    return 'Đã xảy ra lỗi: $s';
  }

  @override
  void initState() {
    super.initState();
    _auth.authStateChanges.listen((user) async {
      if (user != null) {
        final meta = await _auth.getAppUser(user.uid);
        if (!mounted) return;
        setState(() => _appUser = meta);
      } else {
        if (!mounted) return;
        setState(() => _appUser = null);
      }
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _error = null;
      _busy = true;
      _appUser = null;
    });
    try {
      if (_isLogin) {
        await _auth.signIn(_emailCtrl.text.trim(), _passwordCtrl.text.trim());
      } else {
        await _auth.signUp(_emailCtrl.text.trim(), _passwordCtrl.text.trim());
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _viAuthError(e));
    } catch (e) {
      setState(() => _error = _viGenericError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _error = null;
      _busy = true;
      _appUser = null;
    });
    try {
      await _auth.signInWithGoogle();
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _viAuthError(e));
    } catch (e) {
      setState(() => _error = _viGenericError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startPhoneSignIn() async {
    final navigator = Navigator.of(context);
    final phoneCtrl = TextEditingController();
    final smsCtrl = TextEditingController();
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocalState) {
            bool localBusy = false;
            Future<void> runBusy(Future<void> Function() fn) async {
              setLocalState(() => localBusy = true);
              try {
                await fn();
              } finally {
                setLocalState(() => localBusy = false);
              }
            }

            return AlertDialog(
              title: const Text('Đăng nhập bằng SĐT'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Số điện thoại',
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  if (_phoneVerId != null || _webConfirmation != null)
                    TextField(
                      controller: smsCtrl,
                      decoration: const InputDecoration(labelText: 'Mã SMS'),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: localBusy ? null : () => Navigator.pop(ctx),
                  child: const Text('Đóng'),
                ),
                if (_phoneVerId == null && _webConfirmation == null)
                  ElevatedButton(
                    onPressed: localBusy
                        ? null
                        : () async {
                            setState(() => _error = null);
                            final raw = phoneCtrl.text.trim();
                            String e164;
                            try {
                              e164 = ViValidators.toE164Vi(raw);
                            } on FormatException catch (e) {
                              setState(() => _error = e.message);
                              return;
                            }
                            await runBusy(() async {
                              try {
                                if (kIsWeb) {
                                  final conf = await _auth.webSignInWithPhone(
                                    e164,
                                  );
                                  if (!mounted) return;
                                  setState(() => _webConfirmation = conf);
                                } else {
                                  await _auth.verifyPhone(
                                    phoneNumber: e164,
                                    onVerified: (cred) async {
                                      await _auth.signInWithSmsCredential(cred);
                                      if (mounted) {
                                        setState(() {
                                          _phoneVerId = null;
                                          _webConfirmation = null;
                                        });
                                        navigator.pop();
                                      }
                                    },
                                    onFailed: (e) {
                                      if (mounted) {
                                        setState(
                                          () => _error = _viAuthError(e),
                                        );
                                      }
                                    },
                                    onCodeSent: (verId, _) {
                                      if (mounted) {
                                        setState(() => _phoneVerId = verId);
                                      }
                                    },
                                    onAutoRetrievalTimeout: (verId) {
                                      if (mounted) {
                                        setState(() => _phoneVerId = verId);
                                      }
                                    },
                                  );
                                }
                              } on FirebaseAuthException catch (e) {
                                if (mounted)
                                  setState(() => _error = _viAuthError(e));
                              } catch (e) {
                                if (mounted)
                                  setState(() => _error = _viGenericError(e));
                              }
                            });
                          },
                    child: localBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Gửi mã'),
                  )
                else
                  ElevatedButton(
                    onPressed: localBusy
                        ? null
                        : () async {
                            final code = smsCtrl.text.trim();
                            if (code.length < 4) {
                              setState(() => _error = 'Mã SMS không hợp lệ');
                              return;
                            }
                            await runBusy(() async {
                              try {
                                if (kIsWeb && _webConfirmation != null) {
                                  await _auth.webConfirmWithSms(
                                    _webConfirmation!,
                                    code,
                                  );
                                } else if (_phoneVerId != null) {
                                  await _auth.signInWithSmsCode(
                                    verificationId: _phoneVerId!,
                                    smsCode: code,
                                  );
                                }
                                if (mounted) {
                                  setState(() {
                                    _phoneVerId = null;
                                    _webConfirmation = null;
                                  });
                                  navigator.pop();
                                }
                              } catch (e) {
                                setState(() => _viGenericError(e));
                              }
                            });
                          },
                    child: localBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Xác nhận mã'),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeController.instance.isDark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng nhập'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Chế độ sáng' : 'Chế độ tối',
            icon: Icon(isDark ? Icons.wb_sunny : Icons.nightlight_round),
            onPressed: () => setState(() {
              ThemeController.instance.toggle();
            }),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_auth.currentUser != null && _appUser != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.onBackground.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Vai trò: ${_appUser!.role} - ${_appUser!.email}',
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onBackground.withOpacity(0.70),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _emailCtrl,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onBackground.withOpacity(0.70),
                      ),
                    ),
                    validator: (v) => ViValidators.emailErrorVi(v ?? ''),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordCtrl,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu',
                      labelStyle: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onBackground.withOpacity(0.70),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Tối thiểu 6 ký tự'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() => _isLogin = !_isLogin),
                        child: Text(
                          _isLogin
                              ? 'Tạo tài khoản'
                              : 'Đã có tài khoản? Đăng nhập',
                          style: const TextStyle(color: Colors.blue),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_isLogin ? 'Đăng nhập' : 'Đăng ký'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _signInWithGoogle,
                          icon: const Icon(Icons.g_mobiledata),
                          label: const Text('Đăng nhập Google'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _startPhoneSignIn,
                          icon: const Icon(Icons.sms),
                          label: const Text('Đăng nhập bằng SMS'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_busy) ...[
              const SizedBox(height: 12),
              const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            ],
          ],
        ),
      ),
    );
  }
}
