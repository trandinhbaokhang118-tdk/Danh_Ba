import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  // Lazy access to avoid initializing Firebase when not configured (e.g., Web without options)
  FirebaseAuth get _firebaseAuth => FirebaseAuth.instance;

  // Luồng trạng thái xác thực
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
  User? get currentUser => _firebaseAuth.currentUser;

  // Đăng ký
  Future<void> signUp(String email, String password) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Đăng nhập
  Future<void> signIn(String email, String password) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Đăng nhập ẩn danh (dùng để lưu nhanh số vừa bấm ở bàn phím)
  Future<User?> signInAnonymously() async {
    try {
      final cred = await _firebaseAuth.signInAnonymously();
      return cred.user;
    } catch (_) {
      return null; // an toàn khi Web chưa cấu hình Firebase
    }
  }

  // Đăng xuất
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
