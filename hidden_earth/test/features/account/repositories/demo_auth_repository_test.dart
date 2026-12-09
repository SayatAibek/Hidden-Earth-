import 'package:flutter_test/flutter_test.dart';

import 'package:hidden_earth/features/account/repositories/demo_auth_repository.dart';

import '../../../helpers/fake_session_store.dart';

void main() {
  group('DemoAuthRepository', () {
    test('starts without a session', () async {
      final repo = DemoAuthRepository(FakeSessionStore());

      final user = await repo.restoreSession();

      expect(user, isNull);
    });

    test('signs in with demo credentials', () async {
      final repo = DemoAuthRepository(FakeSessionStore());

      final user = await repo.signIn(
        email: DemoAuthRepository.demoEmail,
        password: DemoAuthRepository.demoPassword,
      );

      expect(user.displayName, 'Demo Explorer');
      expect(user.email, DemoAuthRepository.demoEmail);
    });

    test('rejects incorrect credentials', () async {
      final repo = DemoAuthRepository(FakeSessionStore());

      await expectLater(
        repo.signIn(email: 'wrong@example.com', password: 'wrong'),
        throwsA(isA<FormatException>()),
      );
    });

    test('restores and clears session', () async {
      final store = FakeSessionStore();
      final repo = DemoAuthRepository(store);

      await repo.signIn(
        email: DemoAuthRepository.demoEmail,
        password: DemoAuthRepository.demoPassword,
      );

      expect(await repo.restoreSession(), isNotNull);

      await repo.signOut();

      expect(await repo.restoreSession(), isNull);
    });
  });
}
