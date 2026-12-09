import '../models/app_user.dart';
import 'auth_repository.dart';
import 'session_store.dart';

class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._store);

  final SessionStore _store;

  static const demoEmail = 'explorer@hiddenearth.demo';
  static const demoPassword = 'Explore123!';

  static const _demoSession = 'hidden-earth-demo-session-v1';

  static const _demoUser = AppUser(
    email: demoEmail,
    displayName: 'Demo Explorer',
  );

  @override
  Future<AppUser?> restoreSession() async {
    final storedSession = await _store.read();

    if (storedSession == _demoSession) {
      return _demoUser;
    }

    return null;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().toLowerCase() != demoEmail || password != demoPassword) {
      throw const FormatException('Incorrect demo email or password');
    }

    await _store.write(_demoSession);

    return _demoUser;
  }

  @override
  Future<void> signOut() async {
    await _store.clear();
  }
}
