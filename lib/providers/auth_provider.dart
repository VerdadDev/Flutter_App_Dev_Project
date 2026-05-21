import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages Firebase Authentication state and exposes it to the widget tree via
/// [ChangeNotifier].
///
/// Handles registration, login, profile updates, and logout. All async
/// operations set [_isLoading] so the UI can show a spinner and disable
/// buttons while a request is in flight.
class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ── Convenience getters backed by FirebaseAuth.currentUser ───────────────

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;
  String get name => _auth.currentUser?.displayName ?? '';
  String get email => _auth.currentUser?.email ?? '';

  /// Local file path of the user's chosen avatar image (not stored in Firebase;
  /// lives only in memory for the session).
  String _avatarPath = '';
  String get avatarPath => _avatarPath;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Injected by [main.dart] after construction. Called with the new user's UID
  /// so [TaskProvider] can migrate guest tasks immediately after registration.
  Future<int> Function(String uid)? onRegisterSuccess;

  // ── LOAD SAVED AVATAR ─────────────────────────────────────────────────────
  Future<void> loadSavedAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = _auth.currentUser?.uid ?? '';
    _avatarPath = prefs.getString('avatar_$uid') ?? '';
    notifyListeners();
  }

  // ── Auth Operations ───────────────────────────────────────────────────────

  /// Creates a new Firebase account, updates the display name, and triggers
  /// guest-task migration via [onRegisterSuccess].
  ///
  /// Returns `null` on success, or a human-readable error string on failure.
  Future<String?> register(
    String name,
    String email,
    String password, {
    String avatarPath = '',
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await cred.user?.updateDisplayName(name.trim());
      _avatarPath = avatarPath;

      // Migrate any guest tasks to this new account
      if (onRegisterSuccess != null && cred.user != null) {
        await onRegisterSuccess!(cred.user!.uid);
      }

      notifyListeners();
      return null; // null = success
    } on FirebaseAuthException catch (e) {
      return _authError(e.code);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Signs the user in with email and password.
  ///
  /// Returns `null` on success, or a human-readable error string on failure.
  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      notifyListeners();
      return null; // null = success
    } on FirebaseAuthException catch (e) {
      return _authError(e.code);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

    // ── FORGOT PASSWORD ───────────────────────────────────────────────────────
  Future<String?> forgotPassword(String email) async {
    if (email.trim().isEmpty) return 'Please enter your email address.';
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e.code);
    }
  }

  /// Updates the Firebase profile fields that were provided.
  ///
  /// Email changes use [verifyBeforeUpdateEmail] so Firebase sends a
  /// verification link before applying the change, preventing accidental
  /// account lockout.
  Future<void> updateProfile({
    String? name,
    String? email,
    String? avatarPath,
  }) async {
    if (name != null && name.isNotEmpty) {
      await _auth.currentUser?.updateDisplayName(name);
    }
    if (email != null && email.isNotEmpty) {
      await _auth.currentUser?.verifyBeforeUpdateEmail(email);
    }
    if (avatarPath != null) _avatarPath = avatarPath;
    notifyListeners();
  }

  /// Signs out and clears the in-memory avatar path.
  Future<void> logout() async {
    await _auth.signOut();
    _avatarPath = '';
    notifyListeners();
  }

  // ── Error Mapping ─────────────────────────────────────────────────────────

  /// Converts a Firebase error [code] into a user-friendly message.
  /// Unknown codes fall back to a generic message to avoid leaking internals.
  String _authError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
