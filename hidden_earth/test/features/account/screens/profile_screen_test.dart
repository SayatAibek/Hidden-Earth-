import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:hidden_earth/features/account/providers/auth_notifier.dart';
import 'package:hidden_earth/features/account/repositories/demo_auth_repository.dart';
import 'package:hidden_earth/features/account/screens/profile_screen.dart';
import 'package:hidden_earth/features/collection/models/saved_place.dart';
import 'package:hidden_earth/features/collection/providers/collection_notifier.dart';
import 'package:hidden_earth/features/collection/repositories/fake_saved_place_repository.dart';

import '../../../helpers/fake_session_store.dart';

void main() {
  testWidgets('Profile shows empty statistics', (tester) async {
    final collection = CollectionNotifier(FakeSavedPlaceRepository());

    final auth = AuthNotifier(DemoAuthRepository(FakeSessionStore()));

    await collection.load();
    await auth.restore();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CollectionNotifier>.value(value: collection),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        ],
        child: MaterialApp(home: ProfileScreen(onOpenMyPlaces: () {})),
      ),
    );

    expect(find.text('Guest Explorer'), findsOneWidget);
    expect(find.text('Saved Places'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('Visited'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(4));

    await tester.pumpWidget(const SizedBox.shrink());
    collection.dispose();
    auth.dispose();
  });

  testWidgets('Profile updates after saving a place', (tester) async {
    final collection = CollectionNotifier(FakeSavedPlaceRepository());

    final auth = AuthNotifier(DemoAuthRepository(FakeSessionStore()));

    await auth.restore();

    await collection.savePlace(
      const SavedPlace(
        placeId: 'R1769713',
        name: 'Salar de Uyuni',
        country: 'Bolivia',
        category: 'Nature',
        status: 'visited',
      ),
    );

    var openedMyPlaces = false;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CollectionNotifier>.value(value: collection),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        ],
        child: MaterialApp(
          home: ProfileScreen(
            onOpenMyPlaces: () {
              openedMyPlaces = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('1'), findsNWidgets(2));

    await tester.ensureVisible(find.text('My Places'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Places'));

    expect(openedMyPlaces, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    collection.dispose();
    auth.dispose();
  });
}
