import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this.auth);

  final FirebaseAuth auth;
  bool isLoading = false;
  String? errorMessage;
  bool _disposed = false;

  Future<void> submit(String email, String password, {bool create = false}) =>
      _run(
        () => create
            ? auth.createUserWithEmailAndPassword(
                email: email,
                password: password,
              )
            : auth.signInWithEmailAndPassword(email: email, password: password),
      );

  Future<void> google() => _run(
    () => kIsWeb
        ? auth.signInWithPopup(GoogleAuthProvider())
        : auth.signInWithProvider(GoogleAuthProvider()),
  );

  Future<void> _run(Future<UserCredential> Function() signIn) async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await signIn();
    } on FirebaseAuthException catch (error) {
      errorMessage = switch (error.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Email or password is incorrect.',
        'email-already-in-use' => 'An account already uses that email.',
        'network-request-failed' => 'Check your connection and try again.',
        'weak-password' => 'Choose a stronger password.',
        _ => 'Sign-in could not be completed. Please try again.',
      };
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
