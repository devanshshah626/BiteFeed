import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../repositories/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({AuthRepository? authRepository})
    : _authRepository = authRepository ?? AuthRepository();

  final AuthRepository _authRepository;
  bool _disposed = false;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    return _runAuthAction(
      () => _authRepository.signIn(email: email, password: password),
    );
  }

  Future<bool> createAccount({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      () => _authRepository.createAccount(email: email, password: password),
    );
  }

  Future<bool> google() => _runAuthAction(_authRepository.signInWithGoogle);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (error) {
      if (kDebugMode) {
        debugPrint('Firebase Auth error: ${error.code} ${error.message}');
      }
      _errorMessage = _messageFor(error);
      return false;
    } catch (_) {
      _errorMessage = 'Could not connect to Firebase. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  String _messageFor(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Email or password is incorrect.',
      'user-disabled' => 'This account has been disabled.',
      'email-already-in-use' => 'An account already exists for this email.',
      'weak-password' ||
      'password-does-not-meet-requirements' => 'Choose a stronger password.',
      'operation-not-allowed' =>
        'Email and password sign-in is not enabled for this Firebase project.',
      'too-many-requests' => 'Too many attempts. Wait a moment and try again.',
      'network-request-failed' =>
        'Check your internet connection and try again.',
      _ => 'Authentication failed. Please check your details and try again.',
    };
  }
}
