import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

/// Shared helpers for Firebase Authentication screens.
class AuthHelpers {
  const AuthHelpers._();

  /// Returns `true` if Firebase is initialized; otherwise shows a SnackBar
  /// explaining how to complete setup and returns `false`.
  static bool ensureFirebaseInitialized(BuildContext context) {
    if (Firebase.apps.isNotEmpty) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Firebase is not initialized yet. Run flutterfire configure first.',
        ),
      ),
    );
    return false;
  }

  /// Returns the active Firebase user if Firebase is initialized, else `null`.
  static User? get currentUser =>
      Firebase.apps.isNotEmpty ? FirebaseAuth.instance.currentUser : null;

  /// Returns a display name for the current user (or `'Guest'` if signed out).
  static String currentDisplayName() {
    final user = currentUser;
    if (user == null) return 'Guest';
    final name = user.displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = user.email?.trim() ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'Student';
  }

  /// Returns the current user's email (or `'Not signed in'` for guests).
  static String currentEmail() {
    final email = currentUser?.email?.trim() ?? '';
    return email.isNotEmpty ? email : 'Guest mode';
  }

  /// Maps common FirebaseAuthException codes to user-friendly messages.
  static String mapAuthError(String code, String? message) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with that email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Console.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return message ?? 'Authentication failed. Please try again.';
    }
  }
}
