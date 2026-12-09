import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:hidden_earth/features/collection/providers/collection_notifier.dart';
import 'package:hidden_earth/features/collection/repositories/fake_saved_place_repository.dart';
import 'package:hidden_earth/features/explore/models/opentripmap_place.dart';
import 'package:hidden_earth/features/explore/repositories/fake_opentripmap_repository.dart';
import 'package:hidden_earth/features/explore/screens/opentripmap_details_screen.dart';

void main() {
  testWidgets('Save button adds place to collection', (tester) async {
    final collection = CollectionNotifier(FakeSavedPlaceRepository());

    const place = OpenTripMapPlace(
      xid: 'R1769713',
      name: 'Salar de Uyuni',
      kinds: 'natural',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionNotifier>.value(
        value: collection,
        child: MaterialApp(
          home: OpenTripMapDetailsScreen(
            place: place,
            repository: FakeOpenTripMapRepository(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Save to My Places'), findsOneWidget);

    await tester.tap(find.text('Save to My Places'));

    await tester.pumpAndSettle();

    expect(collection.places.length, 1);
    expect(collection.places.first.name, 'Salar de Uyuni');

    collection.dispose();
  });
}
