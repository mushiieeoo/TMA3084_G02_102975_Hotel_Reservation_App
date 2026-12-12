/// The signed-in user, without any Firebase types.
class AppUser {
  const AppUser({required this.uid, this.email});

  final String uid;
  final String? email;
}

/// A message the screen can show when sign-up or login fails.
class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The screens depend on this contract only. The app gets
/// FirebaseAuthService; the tests get a fake.
abstract class AuthService {
  Stream<AppUser?> authStateChanges();
  Future<void> register(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
}

/// Turns a FirebaseAuthException code into one friendly sentence.
String authMessageForCode(String code) {
  switch (code) {
    case 'email-already-in-use':
      return 'An account already exists for that email.';
    case 'invalid-email':
      return 'That email address is not valid.';
    case 'weak-password':
      return 'Password is too weak. Use at least 6 characters.';
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'Email or password is incorrect.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a moment and try again.';
    case 'network-request-failed':
      return 'No internet connection. Check it and try again.';
    case 'operation-not-allowed':
      return 'Email/Password sign-in is not enabled in Firebase.';
    default:
      return 'Something went wrong. Please try again.';
  }
}
