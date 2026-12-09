import 'package:hidden_earth/core/storage/secure_store.dart';

class FakeSecureStore implements SecureStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<void> deleteToken() async {
    token = null;
  }
}
