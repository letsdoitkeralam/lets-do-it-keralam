import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign In with email & password
  Future<User?> signIn(String email, String password) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e, stackTrace) {
      // Print real Firebase error in yellow
      debugPrint('\x1B[33m[AUTH ERROR - signIn]\x1B[0m');
      debugPrint('\x1B[33m  Code    : ${e.code}\x1B[0m');
      debugPrint('\x1B[33m  Message : ${e.message}\x1B[0m');
      debugPrint('\x1B[33m  Stack   : $stackTrace\x1B[0m');
      throw _handleAuthException(e);
    } catch (e, stackTrace) {
      debugPrint('\x1B[33m[AUTH ERROR - signIn unexpected] $e\x1B[0m');
      debugPrint('\x1B[33m  Stack: $stackTrace\x1B[0m');
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign Up with email & password
  Future<User?> signUp(String email, String password) async {
    try {
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
      return user;
    } on FirebaseAuthException catch (e, stackTrace) {
      // Print real Firebase error in yellow
      debugPrint('\x1B[33m[AUTH ERROR - signUp]\x1B[0m');
      debugPrint('\x1B[33m  Code    : ${e.code}\x1B[0m');
      debugPrint('\x1B[33m  Message : ${e.message}\x1B[0m');
      debugPrint('\x1B[33m  Stack   : $stackTrace\x1B[0m');
      throw _handleAuthException(e);
    } catch (e, stackTrace) {
      debugPrint('\x1B[33m[AUTH ERROR - signUp unexpected] $e\x1B[0m');
      debugPrint('\x1B[33m  Stack: $stackTrace\x1B[0m');
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e, stackTrace) {
      debugPrint('\x1B[33m[AUTH ERROR - signOut] $e\x1B[0m');
      debugPrint('\x1B[33m  Stack: $stackTrace\x1B[0m');
      throw 'Failed to sign out. Please try again.';
    }
  }

  // Handle FirebaseAuthException and map to readable messages
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please check your credentials.';
      case 'email-already-in-use':
        return 'This email address is already registered.';
      case 'weak-password':
        return 'The password is too weak. Please use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is disabled in Firebase.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'network-request-failed':
        return 'Network connection failed. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed. Code: ${e.code}';
    }
  }
}
