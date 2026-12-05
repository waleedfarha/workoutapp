import 'package:firebase_auth/firebase_auth.dart';

enum AuthSession { signedOut, unverified, verified }

abstract class AuthService {
  String? get email;
  Future<AuthSession> restoreSession();
  Future<void> signUp(String email, String password);
  Future<bool> signIn(String email, String password);
  Future<void> sendVerificationEmail();
  Future<bool> checkEmailVerified();
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  String? get email => _auth.currentUser?.email;

  @override
  Future<AuthSession> restoreSession() async {
    final user = await _auth.authStateChanges().first;
    if (user == null) return AuthSession.signedOut;
    await user.reload();
    final refreshed = _auth.currentUser;
    if (refreshed == null) return AuthSession.signedOut;
    return refreshed.emailVerified
        ? AuthSession.verified
        : AuthSession.unverified;
  }

  @override
  Future<void> signUp(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<bool> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Sign-in completed without a user.');
    }
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No signed-in user.');
    await user.sendEmailVerification();
  }

  @override
  Future<bool> checkEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No signed-in user.');
    await user.reload();
    final refreshed = _auth.currentUser;
    if (refreshed == null) throw StateError('No signed-in user.');
    if (!refreshed.emailVerified) return false;
    await _auth.signOut();
    return true;
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'email-already-in-use' =>
        'An account already uses this email. Please sign in.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a stronger password.',
      'invalid-credential' ||
      'user-not-found' ||
      'wrong-password' => 'Incorrect email or password.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' => 'Check your connection and try again.',
      'user-disabled' => 'This account has been disabled.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
  return 'Something went wrong. Please try again.';
}
