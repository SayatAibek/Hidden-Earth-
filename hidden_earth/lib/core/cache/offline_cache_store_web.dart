import 'package:shared_preferences/shared_preferences.dart';

import 'offline_cache_store.dart';

class WebOfflineCacheStore implements OfflineCacheStore {
  WebOfflineCacheStore(this._preferences);

  final SharedPreferencesAsync _preferences;

  String _key(String key) => 'hidden_earth_cache_$key';

  @override
  Future<String?> read(String key) {
    return _preferences.getString(_key(key));
  }

  @override
  Future<void> write(String key, String value) {
    return _preferences.setString(_key(key), value);
  }
}

OfflineCacheStore createOfflineCacheStore() {
  return WebOfflineCacheStore(SharedPreferencesAsync());
}
