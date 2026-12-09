import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_earth/features/explore/models/opentripmap_place.dart';

void main() {
  group('OpenTripMapPlace', () {
    test('parses nested coordinates', () {
      final place = OpenTripMapPlace.fromJson({
        'xid': 'R1769713',
        'name': 'Salar de Uyuni',
        'kinds': 'natural,interesting_places',
        'dist': 8247,
        'point': {'lat': -20.204, 'lon': -67.515},
      });

      expect(place.xid, 'R1769713');
      expect(place.latitude, -20.204);
      expect(place.longitude, -67.515);
      expect(place.category, 'Nature');
      expect(place.distance, 8247.0);
    });

    test('supports nullable optional fields', () {
      final place = OpenTripMapPlace.fromJson({
        'xid': '123',
        'name': 'Unknown',
      });

      expect(place.point, isNull);
      expect(place.distance, isNull);
      expect(place.kinds, '');
    });

    test('toJson/fromJson round-trip', () {
      final place = OpenTripMapPlace.fromJson({
        'xid': '2',
        'name': 'Love Valley',
        'kinds': 'natural',
        'point': {'lat': 38.65, 'lon': 34.82},
        'dist': 150,
      });

      final parsed = OpenTripMapPlace.fromJson(place.toJson());

      expect(parsed.toJson(), place.toJson());
    });

    test('wrong xid type throws TypeError', () {
      expect(
        () => OpenTripMapPlace.fromJson({
          'xid': 123,
          'name': 'Wrong',
          'kinds': 'natural',
        }),
        throwsA(isA<TypeError>()),
      );
    });

    test('copyWith does not modify original', () {
      final place = OpenTripMapPlace.fromJson({
        'xid': '3',
        'name': 'Old',
        'kinds': 'historic',
      });

      final updated = place.copyWith(name: 'New');

      expect(place.name, 'Old');
      expect(updated.name, 'New');
      expect(updated.category, 'Historical');
    });

    test('ignores whitespace-only place names', () {
      final place = OpenTripMapPlace.fromJson({'xid': '4', 'name': '   '});

      expect(place.hasName, isFalse);
    });
  });
}
