import 'package:hidden_earth/features/account/repositories/session_store.dart';

class FakeSessionStore implements SessionStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String newValue) async {
    value = newValue;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}
