import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:hidden_earth/main.dart';

import 'package:hidden_earth/core/api/unauthorized_handling_client.dart';

import 'package:hidden_earth/features/account/providers/auth_notifier.dart';
import 'package:hidden_earth/features/account/repositories/demo_auth_repository.dart';
import 'package:hidden_earth/features/account/repositories/session_store.dart';
import 'package:hidden_earth/features/account/screens/login_screen.dart';

import 'package:hidden_earth/features/collection/providers/collection_notifier.dart';
import 'package:hidden_earth/features/collection/repositories/fake_saved_place_repository.dart';

import 'package:hidden_earth/features/explore/providers/opentripmap_explore_notifier.dart';
import 'package:hidden_earth/features/explore/repositories/fake_opentripmap_repository.dart';
import 'package:hidden_earth/features/explore/repositories/opentripmap_source.dart';

// =====================================================
// FAKE SESSION STORAGE
// =====================================================

class MemorySessionStore implements SessionStore {
  String? _session;

  @override
  Future<String?> read() async {
    return _session;
  }

  @override
  Future<void> write(String value) async {
    _session = value;
  }

  @override
  Future<void> clear() async {
    _session = null;
  }
}

// =====================================================
// AUTH GATE WIDGET TESTS
// =====================================================

void main() {
  late MemorySessionStore store;
  late AuthNotifier auth;

  late FakeOpenTripMapRepository exploreRepository;
  late OpenTripMapExploreNotifier explore;

  late CollectionNotifier collection;

  // =====================================================
  // TEST SETUP
  // =====================================================

  setUp(() {
    store = MemorySessionStore();

    auth = AuthNotifier(DemoAuthRepository(store));

    exploreRepository = FakeOpenTripMapRepository();

    explore = OpenTripMapExploreNotifier(exploreRepository);

    collection = CollectionNotifier(FakeSavedPlaceRepository());
  });

  // =====================================================
  // TEST WINDOW SIZE
  // Fix for RenderFlex overflow during widget tests.
  // =====================================================

  Future<void> prepareTestWindow(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1000));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });
  }

  // =====================================================
  // BUILD TEST APPLICATION
  // =====================================================

  Widget createTestApp() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthNotifier>.value(value: auth),

        Provider<OpenTripMapSource>.value(value: exploreRepository),

        ChangeNotifierProvider<OpenTripMapExploreNotifier>.value(
          value: explore,
        ),

        ChangeNotifierProvider<CollectionNotifier>.value(value: collection),
      ],
      child: const MaterialApp(home: AuthGate()),
    );
  }

  // =====================================================
  // F12 - AUTH GATE TESTS
  // =====================================================

  group('F12 - AuthGate widget tests', () {
    // -------------------------------------------------
    // TEST 1: LOADING SCREEN
    // -------------------------------------------------

    testWidgets('shows loading before session restore', (tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    // -------------------------------------------------
    // TEST 2: LOGIN SCREEN
    // -------------------------------------------------

    testWidgets('shows Login when signed out', (tester) async {
      await auth.restore();

      await tester.pumpWidget(createTestApp());

      expect(find.byType(LoginScreen), findsOneWidget);

      expect(auth.isSignedIn, isFalse);
    });

    // -------------------------------------------------
    // TEST 3: SUCCESSFUL LOGIN
    // -------------------------------------------------

    testWidgets('shows app after successful login', (tester) async {
      // Use a larger test viewport.
      await prepareTestWindow(tester);

      final success = await auth.login(
        email: DemoAuthRepository.demoEmail,
        password: DemoAuthRepository.demoPassword,
      );

      expect(success, isTrue);
      expect(auth.isSignedIn, isTrue);

      await tester.pumpWidget(createTestApp());

      await tester.pumpAndSettle();

      // AuthGate should display HiddenEarthHome.
      expect(find.byType(HiddenEarthHome), findsOneWidget);

      // Explore screen should be visible.
      expect(find.text('Discover hidden places'), findsOneWidget);
    });

    // -------------------------------------------------
    // TEST 4: HTTP 401 -> RETURN TO LOGIN
    // -------------------------------------------------

    testWidgets('HTTP 401 returns user to Login', (tester) async {
      // Use a larger test viewport.
      await prepareTestWindow(tester);

      // Step 1: Sign in.
      final success = await auth.login(
        email: DemoAuthRepository.demoEmail,
        password: DemoAuthRepository.demoPassword,
      );

      expect(success, isTrue);

      await tester.pumpWidget(createTestApp());

      await tester.pumpAndSettle();

      // User starts in authenticated state.
      expect(auth.isSignedIn, isTrue);

      expect(find.byType(HiddenEarthHome), findsOneWidget);

      // Step 2: Mock API returns HTTP 401.
      final client = UnauthorizedHandlingClient(
        MockClient((request) async {
          return http.Response('', 401);
        }),
        onUnauthorized: auth.expireSession,
      );

      // Step 3: Send the test request.
      final response = await client.get(Uri.https('example.com', '/test'));

      expect(response.statusCode, 401);

      // Step 4: Rebuild AuthGate.
      await tester.pumpAndSettle();

      // User should be logged out.
      expect(auth.isSignedIn, isFalse);

      // Login screen should be displayed.
      expect(find.byType(LoginScreen), findsOneWidget);

      // Authenticated home should disappear.
      expect(find.byType(HiddenEarthHome), findsNothing);

      client.close();
    });
  });
}
