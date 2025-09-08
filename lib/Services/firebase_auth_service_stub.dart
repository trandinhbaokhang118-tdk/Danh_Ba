class FirebaseAuthService {
  // No-op stub for Web when Firebase isn’t configured
  Stream<dynamic> get authStateChanges => const Stream.empty();
  dynamic get currentUser => null;

  Future<dynamic> signInAnonymously() async => null;
  Future<void> signOut() async {}
  Future<void> signIn(String email, String password) async {}
  Future<void> signUp(String email, String password) async {}
}
