import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SessionStore {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class SecureSessionStore implements SessionStore {
  SecureSessionStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'hidden_earth_demo_session';

  @override
  Future<String?> read() {
    return _storage.read(key: _key);
  }

  @override
  Future<void> write(String value) {
    return _storage.write(key: _key, value: value);
  }

  @override
  Future<void> clear() {
    return _storage.delete(key: _key);
  }
}
