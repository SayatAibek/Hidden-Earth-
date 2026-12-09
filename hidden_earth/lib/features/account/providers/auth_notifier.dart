import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isBusy = false;
  bool _initialized = false;
  String? _error;

  AppUser? get user => _user;
  bool get isSignedIn => _user != null;
  bool get isBusy => _isBusy;
  bool get initialized => _initialized;
  String? get error => _error;

  // Restore saved session when the app starts.
  Future<void> restore() async {
    if (_initialized || _isBusy) return;

    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.restoreSession();
    } catch (_) {
      _user = null;
      _error = 'Could not restore demo session.';
    } finally {
      _initialized = true;
      _isBusy = false;
      notifyListeners();
    }
  }

  // Sign in with demo credentials.
  Future<bool> login({required String email, required String password}) async {
    if (_isBusy) return false;

    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.signIn(email: email, password: password);

      _initialized = true;
      return true;
    } on FormatException {
      _error = 'Incorrect email or password.';
      return false;
    } catch (_) {
      _error = 'Unable to sign in. Please try again.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  // Sign out when user taps Logout.
  Future<bool> logout() async {
    if (_isBusy) return false;

    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.signOut();
      _user = null;
      return true;
    } catch (_) {
      _error = 'Unable to sign out.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  // Handle HTTP 401 Unauthorized.
  Future<void> expireSession() async {
    if (!isSignedIn) return;

    // Immediately hide authenticated screens.
    _user = null;
    _initialized = true;
    _error = 'Session expired. Please sign in again.';
    notifyListeners();

    // Remove the saved demo session.
    try {
      await _repository.signOut();
    } catch (error, stackTrace) {
      debugPrint(
        'Could not clear expired session: $error\n'
        '$stackTrace',
      );
    }
  }
}
