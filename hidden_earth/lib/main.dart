import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load saved settings before displaying the app.
  final themeNotifier = ThemeSettingsNotifier(
    SharedPrefsThemeSettingsRepository(SharedPreferencesAsync()),
  );

  await themeNotifier.load();

  // 2. Create demo authentication.
  final authRepository = DemoAuthRepository(
    SecureSessionStore(FlutterSecureStorage()),
  );

  final authNotifier = AuthNotifier(authRepository);

  // Restore the saved login session.
  await authNotifier.restore();

  // 3. OpenTripMap: real or fake repository.
  final OpenTripMapSource exploreRepository;

  if (Env.useFakes) {
    exploreRepository = FakeOpenTripMapRepository();
  } else {
    final apiClient = ApiClient(
      http.Client(),
      host: Env.host,
      secureStore: FlutterSecureStore(FlutterSecureStorage()),
    );

    exploreRepository = CachedOpenTripMapSource(
      OpenTripMapRepository(apiClient, apiKey: Env.openTripMapApiKey),
      createOfflineCacheStore(),
    );
  }

  // 4. MockAPI: real or fake repository.
  //
  // HTTP 401 from MockAPI expires the demo session.
  // OpenTripMap requests do not trigger demo logout.
  final SavedPlaceRepository collectionRepository;

  if (Env.useFakes) {
    collectionRepository = FakeSavedPlaceRepository();
  } else {
    final collectionClient = UnauthorizedHandlingClient(
      http.Client(),
      onUnauthorized: authNotifier.expireSession,
    );

    collectionRepository = HttpSavedPlaceRepository(collectionClient);
  }

  // 5. Start the application with providers.
  runApp(
    MultiProvider(
      providers: [
        // Theme and default destination.
        ChangeNotifierProvider<ThemeSettingsNotifier>.value(
          value: themeNotifier,
        ),

        // Authentication.
        ChangeNotifierProvider<AuthNotifier>.value(value: authNotifier),

        // OpenTripMap data source.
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

        // MockAPI data source.
        Provider<SavedPlaceRepository>.value(value: collectionRepository),

        // My Places state.
        // Data loads only after successful authentication.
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

      // Saved theme preference.
      themeMode: themeSettings.themeMode,

      // Show a helpful error if the API key is missing.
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

    // Wait for session restoration.
    if (!auth.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Not signed in -> Login.
    if (!auth.isSignedIn) {
      return const LoginScreen();
    }

    // Signed in -> Hidden Earth.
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

    // Load saved places only after the user signs in.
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
          // Explore screen.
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
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
