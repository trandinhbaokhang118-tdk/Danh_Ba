import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Models/app_user.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _fs = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> signUp(
    String email,
    String password, {
    String role = 'user',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;
    await _fs.collection('users_meta').doc(uid).set({
      'email': email,
      'role': role,
      'phone': cred.user!.phoneNumber,
      'providerIds': cred.user!.providerData.map((p) => p.providerId).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return cred;
  }

  Future<void> signOut() => _auth.signOut();

  Future<AppUser?> getAppUser(String uid) async {
    final doc = await _fs.collection('users_meta').doc(uid).get();
    if (!doc.exists) return null;
    final map = doc.data() as Map<String, dynamic>;
    return AppUser.fromMap(uid, map);
  }

  Future<void> setRole(String uid, String role) async {
    await _fs.collection('users_meta').doc(uid).set({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _ensureUserMeta(User user) async {
    final ref = _fs.collection('users_meta').doc(user.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'email': user.email ?? '',
        'phone': user.phoneNumber,
        'role': 'user',
        'providerIds': user.providerData.map((p) => p.providerId).toList(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.set({
        'email': user.email ?? FieldValue.delete(),
        'phone': user.phoneNumber,
        'providerIds': user.providerData.map((p) => p.providerId).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  // --- Google Sign-In ---
  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile')
        ..setCustomParameters({'prompt': 'select_account'});
      final cred = await _auth.signInWithPopup(googleProvider);
      await _ensureUserMeta(cred.user!);
      return cred;
    }
    final GoogleSignInAccount? gUser = await GoogleSignIn(
      scopes: const ['email', 'profile'],
    ).signIn();
    if (gUser == null) {
      throw FirebaseAuthException(
        code: 'canceled',
        message: 'Người dùng đã huỷ Google Sign-In',
      );
    }
    final gAuth = await gUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: gAuth.accessToken,
      idToken: gAuth.idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    await _ensureUserMeta(cred.user!);
    return cred;
  }

  // --- Phone (SMS) ---
  Future<void> verifyPhone({
    required String phoneNumber,
    required void Function(PhoneAuthCredential cred) onVerified,
    required void Function(FirebaseAuthException e) onFailed,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String verId) onAutoRetrievalTimeout,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: onVerified,
      verificationFailed: onFailed,
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: onAutoRetrievalTimeout,
    );
  }

  Future<UserCredential> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final cred = await _auth.signInWithCredential(credential);
    await _ensureUserMeta(cred.user!);
    return cred;
  }

  // --- Phone (SMS) for Web ---
  // On Flutter Web, prefer signInWithPhoneNumber which handles reCAPTCHA automatically.
  Future<ConfirmationResult> webSignInWithPhone(String phoneNumber) async {
    return await _auth.signInWithPhoneNumber(phoneNumber);
  }

  Future<UserCredential> webConfirmWithSms(
    ConfirmationResult confirmation,
    String smsCode,
  ) async {
    final cred = await confirmation.confirm(smsCode);
    await _ensureUserMeta(cred.user!);
    return cred;
  }

  // For auto-verification path on Android (verificationCompleted)
  Future<UserCredential> signInWithSmsCredential(
    PhoneAuthCredential credential,
  ) async {
    final cred = await _auth.signInWithCredential(credential);
    await _ensureUserMeta(cred.user!);
    return cred;
  }
}
