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
import 'core/theme/hidden_earth_theme.dart';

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

  final themeNotifier = ThemeSettingsNotifier(
    SharedPrefsThemeSettingsRepository(SharedPreferencesAsync()),
  );
  await themeNotifier.load();

  final authRepository = DemoAuthRepository(
    SecureSessionStore(FlutterSecureStorage()),
  );
  final authNotifier = AuthNotifier(authRepository);
  await authNotifier.restore();

  final OpenTripMapSource exploreRepository;
  if (Env.useFakes) {
    exploreRepository = FakeOpenTripMapRepository();
  } else {
    final apiClient = ApiClient(
      createHttpClient(),
      host: Env.host,
      secureStore: FlutterSecureStore(FlutterSecureStorage()),
    );
    exploreRepository = CachedOpenTripMapSource(
      OpenTripMapRepository(apiClient, apiKey: Env.openTripMapApiKey),
      createOfflineCacheStore(),
    );
  }

  final SavedPlaceRepository collectionRepository;
  if (Env.useFakes) {
    collectionRepository = FakeSavedPlaceRepository();
  } else {
    final collectionClient = UnauthorizedHandlingClient(
      createHttpClient(),
      onUnauthorized: authNotifier.expireSession,
    );
    collectionRepository = HttpSavedPlaceRepository(collectionClient);
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeSettingsNotifier>.value(
          value: themeNotifier,
        ),
        ChangeNotifierProvider<AuthNotifier>.value(value: authNotifier),
        Provider<OpenTripMapSource>.value(value: exploreRepository),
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
        Provider<SavedPlaceRepository>.value(value: collectionRepository),
        ChangeNotifierProvider<CollectionNotifier>(
          create: (_) => CollectionNotifier(collectionRepository),
        ),
      ],
      child: const HiddenEarthApp(),
    ),
  );
}

class HiddenEarthApp extends StatelessWidget {
  const HiddenEarthApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeSettings = context.watch<ThemeSettingsNotifier>();

    return MaterialApp(
      title: 'Hidden Earth',
      debugShowCheckedModeBanner: false,
      theme: HiddenEarthTheme.light,
      darkTheme: HiddenEarthTheme.dark,
      themeMode: themeSettings.themeMode,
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

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    if (!auth.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.isSignedIn) {
      return const LoginScreen();
    }
    return const HiddenEarthHome();
  }
}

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
          const OpenTripMapExploreScreen(),
          const MyPlacesScreen(),
          ProfileScreen(
            onOpenMyPlaces: () {
              setState(() => _selectedIndex = 1);
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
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
