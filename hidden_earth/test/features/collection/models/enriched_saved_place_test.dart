import 'package:flutter_test/flutter_test.dart';

import 'package:hidden_earth/features/collection/models/enriched_saved_place.dart';
import 'package:hidden_earth/features/collection/models/saved_place.dart';

void main() {
  const savedPlace = SavedPlace(
    id: '1',
    placeId: 'W123',
    name: 'Old name',
    country: 'Japan',
    category: 'Nature',
    status: 'planned',
    rating: 5,
    budget: 1000,
    notes: 'My dream trip',
  );

  group('EnrichedSavedPlace JOIN', () {
    test('combines OpenTripMap and MockAPI data', () {
      final combined = EnrichedSavedPlace.join(
        saved: savedPlace,
        details: {
          'xid': 'W123',
          'name': 'Kyoto Temple',
          'kinds': 'historic,interesting_places',
          'address': {'country': 'Japan'},
          'point': {'lat': 35.0116, 'lon': 135.7681},
          'wikipedia_extracts': {'text': 'A beautiful temple in Kyoto.'},
          'preview': {'source': 'https://example.com/kyoto.jpg'},
        },
      );

      // Live data from OpenTripMap.
      expect(combined.title, 'Kyoto Temple');
      expect(combined.category, 'Historical');
      expect(combined.latitude, 35.0116);
      expect(combined.longitude, 135.7681);
      expect(combined.description, 'A beautiful temple in Kyoto.');

      // Personal data remains from MockAPI.
      expect(combined.saved.status, 'planned');
      expect(combined.saved.rating, 5);
      expect(combined.saved.budget, 1000);
      expect(combined.saved.notes, 'My dream trip');
    });

    test('uses saved values when details are missing', () {
      final combined = EnrichedSavedPlace.join(saved: savedPlace, details: {});

      expect(combined.title, 'Old name');
      expect(combined.country, 'Japan');
      expect(combined.category, 'Nature');
      expect(combined.description, isEmpty);
    });

    test('rejects a different OpenTripMap XID', () {
      expect(
        () => EnrichedSavedPlace.join(
          saved: savedPlace,
          details: {'xid': 'W999', 'name': 'Wrong place'},
        ),
        throwsFormatException,
      );
    });
  });
}
