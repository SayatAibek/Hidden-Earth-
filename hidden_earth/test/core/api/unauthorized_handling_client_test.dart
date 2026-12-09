import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:hidden_earth/core/api/unauthorized_handling_client.dart';
import 'package:hidden_earth/features/account/providers/auth_notifier.dart';
import 'package:hidden_earth/features/account/repositories/demo_auth_repository.dart';
import 'package:hidden_earth/features/account/repositories/session_store.dart';

class MemorySessionStore implements SessionStore {
  String? _session;

  @override
  Future<String?> read() async => _session;

  @override
  Future<void> write(String value) async {
    _session = value;
  }

  @override
  Future<void> clear() async {
    _session = null;
  }
}

Future<AuthNotifier> createSignedInAuth(MemorySessionStore store) async {
  final auth = AuthNotifier(DemoAuthRepository(store));

  await auth.restore();

  final success = await auth.login(
    email: DemoAuthRepository.demoEmail,
    password: DemoAuthRepository.demoPassword,
  );

  expect(success, isTrue);
  expect(auth.isSignedIn, isTrue);

  return auth;
}

void main() {
  test('HTTP 401 signs out the user', () async {
    final store = MemorySessionStore();
    final auth = await createSignedInAuth(store);

    final client = UnauthorizedHandlingClient(
      MockClient((_) async => http.Response('Unauthorized', 401)),
      onUnauthorized: auth.expireSession,
    );

    final response = await client.get(
      Uri.https('example.com', '/saved_places'),
    );

    expect(response.statusCode, 401);
    expect(auth.isSignedIn, isFalse);
    expect(await store.read(), isNull);
    expect(auth.error, contains('Session expired'));

    client.close();
    auth.dispose();
  });

  test('HTTP 200 keeps the user signed in', () async {
    final store = MemorySessionStore();
    final auth = await createSignedInAuth(store);

    final client = UnauthorizedHandlingClient(
      MockClient((_) async => http.Response('[]', 200)),
      onUnauthorized: auth.expireSession,
    );

    final response = await client.get(
      Uri.https('example.com', '/saved_places'),
    );

    expect(response.statusCode, 200);
    expect(auth.isSignedIn, isTrue);
    expect(await store.read(), isNotNull);

    client.close();
    auth.dispose();
  });
}
