import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import 'profile_photo_store.dart';

ProfilePhotoStore createProfilePhotoStore() {
  return WebProfilePhotoStore();
}

class WebProfilePhotoStore implements ProfilePhotoStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  static const String _key = 'hidden_earth_profile_photo';

  @override
  Future<Uint8List?> read() async {
    final encoded = await _preferences.getString(_key);

    if (encoded == null || encoded.isEmpty) {
      return null;
    }

    return base64Decode(encoded);
  }

  @override
  Future<void> write(Uint8List bytes) {
    return _preferences.setString(_key, base64Encode(bytes));
  }

  @override
  Future<void> clear() {
    return _preferences.remove(_key);
  }
}
