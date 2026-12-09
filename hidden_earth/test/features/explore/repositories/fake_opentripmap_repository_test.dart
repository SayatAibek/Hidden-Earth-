import 'package:flutter_test/flutter_test.dart';

import 'package:hidden_earth/core/api/api_exception.dart';
import 'package:hidden_earth/features/explore/repositories/fake_opentripmap_repository.dart';

void main() {
  group('FakeOpenTripMapRepository', () {
    test('returns nearby places for Salar de Uyuni', () async {
      final repository = FakeOpenTripMapRepository();

      final places = await repository.getNearbyPlaces(
        latitude: -20.1338,
        longitude: -67.4891,
      );

      expect(places.map((p) => p.name), contains('Salar de Uyuni'));
    });

    test('searches nearby names', () async {
      final repository = FakeOpenTripMapRepository();

      final places = await repository.getNearbyPlaces(
        latitude: 38.64306,
        longitude: 34.82889,
        name: 'Love',
      );

      expect(places.single.name, 'Love Valley');
    });

    test('details are deterministic and offline', () async {
      final repository = FakeOpenTripMapRepository();

      final result = await repository.getPlaceDetails('R1769713');

      expect(result['name'], 'Salar de Uyuni');
    });

    test('can simulate NoConnectionException', () async {
      final repository = FakeOpenTripMapRepository(
        failure: const NoConnectionException(),
      );

      await expectLater(
        repository.getNearbyPlaces(latitude: 0, longitude: 0),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('unknown xid raises NotFoundException', () async {
      final repository = FakeOpenTripMapRepository();

      await expectLater(
        repository.getPlaceDetails('NOT_FOUND'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
