import 'package:firebase_auth/firebase_auth.dart';
import 'failures.dart';

class ExceptionHandler {
  static Failure handle(Object e) {
    if (e is FirebaseAuthException) {
      return AuthFailure(_authMessage(e.code));
    }
    if (e is FirebaseException) {
      return ServerFailure(e.message ?? 'Server error: ${e.code}');
    }
    return ServerFailure(e.toString());
  }

  static String _authMessage(String code) {
    switch (code) {
      case 'invalid-email': return 'Invalid email address.';
      case 'user-disabled': return 'This account has been disabled.';
      case 'user-not-found': return 'No account found for this email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'email-already-in-use': return 'Email already in use.';
      case 'weak-password': return 'Password is too weak.';
      case 'operation-not-allowed': return 'Operation not allowed.';
      case 'network-request-failed': return 'No internet connection.';
      default: return 'Authentication error ($code).';
    }
  }
}
