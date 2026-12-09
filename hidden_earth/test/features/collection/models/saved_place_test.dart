import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_earth/features/collection/models/saved_place.dart';

void main() {
  group('SavedPlace', () {
    test('parses MockAPI JSON', () {
      final place = SavedPlace.fromJson({
        'id': '2',
        'placeId': 'R1769713',
        'name': 'Salar de Uyuni',
        'country': 'Bolivia',
        'category': 'Nature',
        'budget': 500,
        'rating': 5,
        'status': 'wishlist',
      });

      expect(place.id, '2');
      expect(place.placeId, 'R1769713');
      expect(place.name, 'Salar de Uyuni');
      expect(place.budget, 500.0);
      expect(place.rating, 5);
    });

    test('handles missing optional fields', () {
      final place = SavedPlace.fromJson({
        'placeId': 'R1769713',
        'name': 'Salar de Uyuni',
      });

      expect(place.id, isNull);
      expect(place.country, '');
      expect(place.budget, 0);
      expect(place.status, 'wishlist');
    });

    test('request JSON does not include MockAPI ID', () {
      const place = SavedPlace(
        id: '2',
        placeId: 'R1769713',
        name: 'Salar de Uyuni',
        country: 'Bolivia',
        category: 'Nature',
      );

      final json = place.toRequestJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['placeId'], 'R1769713');
    });
  });
}
