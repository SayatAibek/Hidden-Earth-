import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:hidden_earth/core/api/api_client.dart';
import 'package:hidden_earth/core/api/api_exception.dart';
import 'package:hidden_earth/features/explore/models/opentripmap_location.dart';
import 'package:hidden_earth/features/explore/providers/opentripmap_explore_notifier.dart';
import 'package:hidden_earth/features/explore/repositories/fake_opentripmap_repository.dart';
import 'package:hidden_earth/features/explore/repositories/opentripmap_repository.dart';

import '../../../helpers/fake_secure_store.dart';

void main() {
  group('World destination search', () {
    test('country name resolves to city', () {
      expect(resolveDestinationQuery('Japan'), 'Tokyo');

      expect(resolveDestinationQuery('Kazakhstan'), 'Almaty');

      expect(resolveDestinationQuery('Barcelona'), 'Barcelona');
    });

    test('geoname returns city coordinates', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/0.1/en/places/geoname');

        expect(request.url.queryParameters['name'], 'Almaty');

        return http.Response(
          '{"name":"Almaty","country":"KZ",'
          '"lat":43.2389,"lon":76.8897}',
          200,
        );
      });

      final repo = OpenTripMapRepository(
        ApiClient(
          client,
          host: 'api.opentripmap.com',
          secureStore: FakeSecureStore(),
        ),
        apiKey: 'test-key',
      );

      final location = await repo.getLocationByName('Almaty');

      expect(location.name, 'Almaty');
      expect(location.country, 'KZ');
      expect(location.latitude, 43.2389);
      expect(location.longitude, 76.8897);

      client.close();
    });

    test('geoname handles unknown place', () async {
      final client = MockClient((request) async {
        return http.Response('{"status":"NOT_FOUND"}', 200);
      });

      final repo = OpenTripMapRepository(
        ApiClient(
          client,
          host: 'api.opentripmap.com',
          secureStore: FakeSecureStore(),
        ),
        apiKey: 'test-key',
      );

      await expectLater(
        repo.getLocationByName('UnknownPlace'),
        throwsA(isA<NotFoundException>()),
      );

      client.close();
    });

    test('fake search supports Japan', () async {
      final repo = FakeOpenTripMapRepository();

      final location = await repo.getLocationByName('Japan');

      expect(location.name, 'Tokyo');
      expect(location.country, 'JP');
    });

    test('notifier searches Tokyo worldwide', () async {
      final notifier = OpenTripMapExploreNotifier(FakeOpenTripMapRepository());

      await notifier.searchLocation('Tokyo');

      expect(notifier.error, isNull);
      expect(notifier.region, isNull);
      expect(notifier.locationLabel, 'Tokyo, JP');
      expect(notifier.places.map((p) => p.name), contains('Ueno Park'));

      notifier.dispose();
    });

    test('selecting preset resets custom location', () async {
      final notifier = OpenTripMapExploreNotifier(FakeOpenTripMapRepository());

      await notifier.searchLocation('Tokyo');

      await notifier.selectRegion(ExploreRegion.cappadocia);

      expect(notifier.region, ExploreRegion.cappadocia);

      expect(notifier.locationLabel, 'Cappadocia');

      notifier.dispose();
    });
  });
}
