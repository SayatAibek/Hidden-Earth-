import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/api/unauthorized_handling_client.dart';
import 'core/cache/offline_cache_store_factory.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';

import 'features/account/providers/auth_notifier.dart';
import 'features/account/providers/theme_settings_notifier.dart';
import 'features/account/repositories/demo_auth_repository.dart';
import 'features/account/repositories/session_store.dart';
import 'features/account/repositories/theme_settings_repository.dart';
import 'features/account/screens/login_screen.dart';
import 'features/account/screens/profile_screen.dart';

import 'features/collection/providers/collection_notifier.dart';
import 'features/collection/repositories/fake_saved_place_repository.dart';
import 'features/collection/repositories/http_saved_place_repository.dart';
import 'features/collection/repositories/saved_place_repository.dart';
import 'features/collection/screens/my_places_screen.dart';

import 'features/explore/providers/opentripmap_explore_notifier.dart';
import 'features/explore/repositories/cached_opentripmap_source.dart';
import 'features/explore/repositories/fake_opentripmap_repository.dart';
import 'features/explore/repositories/opentripmap_repository.dart';
import 'features/explore/repositories/opentripmap_source.dart';
import 'features/explore/screens/opentripmap_explore_screen.dart';

// =====================================================
// APPLICATION ENTRY POINT
// =====================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load saved theme settings.
  final themeNotifier = ThemeSettingsNotifier(
    SharedPrefsThemeSettingsRepository(SharedPreferencesAsync()),
  );

  await themeNotifier.load();

  // 2. Initialize demo authentication.
  final authRepository = DemoAuthRepository(
    SecureSessionStore(FlutterSecureStorage()),
  );

  final authNotifier = AuthNotifier(authRepository);

  // Restore the previously saved login session.
  await authNotifier.restore();

  // =====================================================
  // OPENTRIPMAP REPOSITORY
  // =====================================================

  final OpenTripMapSource exploreRepository;

  if (Env.useFakes) {
    exploreRepository = FakeOpenTripMapRepository();
  } else {
    final apiClient = ApiClient(
      createHttpClient(),
      host: Env.host,
      secureStore: FlutterSecureStore(FlutterSecureStorage()),
    );

    // F9: Offline caching for OpenTripMap.
    exploreRepository = CachedOpenTripMapSource(
      OpenTripMapRepository(apiClient, apiKey: Env.openTripMapApiKey),
      createOfflineCacheStore(),
    );
  }

  // =====================================================
  // MOCKAPI COLLECTION REPOSITORY
  // =====================================================

  final SavedPlaceRepository collectionRepository;

  if (Env.useFakes) {
    collectionRepository = FakeSavedPlaceRepository();
  } else {
    // F10: HTTP 401 expires the demo session.
    final collectionClient = UnauthorizedHandlingClient(
      createHttpClient(),
      onUnauthorized: authNotifier.expireSession,
    );

    collectionRepository = HttpSavedPlaceRepository(collectionClient);
  }

  // =====================================================
  // DEPENDENCY INJECTION
  // =====================================================

  runApp(
    MultiProvider(
      providers: [
        // Theme settings.
        ChangeNotifierProvider<ThemeSettingsNotifier>.value(
          value: themeNotifier,
        ),

        // Authentication.
        ChangeNotifierProvider<AuthNotifier>.value(value: authNotifier),

        // OpenTripMap repository.
        Provider<OpenTripMapSource>.value(value: exploreRepository),

        // Explore state.
        ChangeNotifierProvider<OpenTripMapExploreNotifier>(
          create: (context) {
            final savedDestination = context
                .read<ThemeSettingsNotifier>()
                .defaultDestination;

            final initialRegion = ExploreRegion.values.firstWhere(
              (region) => region.name == savedDestination,
              orElse: () => ExploreRegion.uyuni,
            );

            return OpenTripMapExploreNotifier(
              exploreRepository,
              initialRegion: initialRegion,
            );
          },
        ),

        // Saved places repository.
        Provider<SavedPlaceRepository>.value(value: collectionRepository),

        // Saved places state.
        ChangeNotifierProvider<CollectionNotifier>(
          create: (_) => CollectionNotifier(collectionRepository),
        ),
      ],
      child: const HiddenEarthApp(),
    ),
  );
}

// =====================================================
// HIDDEN EARTH APP
// =====================================================

class HiddenEarthApp extends StatelessWidget {
  const HiddenEarthApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeSettings = context.watch<ThemeSettingsNotifier>();

    const seedColor = Color(0xFF173B32);

    return MaterialApp(
      title: 'Hidden Earth',
      debugShowCheckedModeBanner: false,

      // Light theme.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
      ),

      // Dark theme.
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      ),

      // Persistent theme selection.
      themeMode: themeSettings.themeMode,

      // Missing API key protection.
      home: !Env.useFakes && Env.openTripMapApiKey.isEmpty
          ? const Scaffold(
              body: Center(
                child: Text(
                  'OpenTripMap API key is missing.\n'
                  'Set OPENTRIPMAP_API_KEY '
                  'in local_config.json.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : const AuthGate(),
    );
  }
}

// =====================================================
// AUTH GATE
// =====================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    // Waiting for session restoration.
    if (!auth.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Not authenticated: show Login.
    if (!auth.isSignedIn) {
      return const LoginScreen();
    }

    // Authenticated: show main application.
    return const HiddenEarthHome();
  }
}

// =====================================================
// MAIN NAVIGATION
// =====================================================

class HiddenEarthHome extends StatefulWidget {
  const HiddenEarthHome({super.key});

  @override
  State<HiddenEarthHome> createState() => _HiddenEarthHomeState();
}

class _HiddenEarthHomeState extends State<HiddenEarthHome> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    // Load My Places after successful login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<CollectionNotifier>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Explore.
          const OpenTripMapExploreScreen(),

          // Saved places.
          const MyPlacesScreen(),

          // Profile.
          ProfileScreen(
            onOpenMyPlaces: () {
              setState(() {
                _selectedIndex = 1;
              });
            },
          ),
        ],
      ),

      // Bottom navigation.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'My Places',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
