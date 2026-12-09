import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:hidden_earth/core/api/api_client.dart';
import 'package:hidden_earth/core/api/api_exception.dart';
import 'package:hidden_earth/features/explore/repositories/opentripmap_repository.dart';

import '../../../helpers/fake_secure_store.dart';

OpenTripMapRepository createRepository(http.Client client) {
  return OpenTripMapRepository(
    ApiClient(
      client,
      host: 'api.opentripmap.com',
      secureStore: FakeSecureStore(),
    ),
    apiKey: 'test-key',
  );
}

void main() {
  group('OpenTripMapRepository', () {
    test('GET radius parses places', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/0.1/en/places/radius');
        expect(request.url.queryParameters['apikey'], 'test-key');

        return http.Response(
          jsonEncode([
            {'xid': 'R1769713', 'name': 'Salar de Uyuni', 'kinds': 'natural'},
          ]),
          200,
        );
      });

      final repo = createRepository(client);

      final places = await repo.getNearbyPlaces(
        latitude: -20.13,
        longitude: -67.49,
      );

      expect(places.single.name, 'Salar de Uyuni');

      client.close();
    });

    test('removes places with blank names', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {'xid': '1', 'name': '', 'kinds': 'natural'},
            {'xid': '2', 'name': 'Love Valley', 'kinds': 'natural'},
          ]),
          200,
        );
      });

      final repo = createRepository(client);

      final places = await repo.getNearbyPlaces(
        latitude: 38.64,
        longitude: 34.82,
      );

      expect(places.length, 1);
      expect(places.single.name, 'Love Valley');

      client.close();
    });

    test('passes name as server-side query', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['name'], 'Love Valley');

        return http.Response('[]', 200);
      });

      final repo = createRepository(client);

      final result = await repo.getNearbyPlaces(
        latitude: 38.64,
        longitude: 34.82,
        name: 'Love Valley',
      );

      expect(result, isEmpty);

      client.close();
    });

    test('GET details uses xid', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/0.1/en/places/xid/R1769713');

        return http.Response('{"xid":"R1769713","name":"Salar de Uyuni"}', 200);
      });

      final repo = createRepository(client);

      final details = await repo.getPlaceDetails('R1769713');

      expect(details['name'], 'Salar de Uyuni');

      client.close();
    });

    test('rejects malformed list response', () async {
      final client = MockClient((request) async {
        return http.Response('{}', 200);
      });

      final repo = createRepository(client);

      await expectLater(
        repo.getNearbyPlaces(latitude: 0, longitude: 0),
        throwsA(isA<BadResponseException>()),
      );

      client.close();
    });

    test('propagates HTTP server errors', () async {
      final client = MockClient((request) async {
        return http.Response('{}', 500);
      });

      final repo = createRepository(client);

      await expectLater(
        repo.getNearbyPlaces(latitude: 0, longitude: 0),
        throwsA(isA<ServerException>()),
      );

      client.close();
    });
  });
}
