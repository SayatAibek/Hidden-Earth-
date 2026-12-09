import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:hidden_earth/features/collection/models/saved_place.dart';
import 'package:hidden_earth/features/collection/repositories/http_saved_place_repository.dart';

void main() {
  const draft = SavedPlace(
    placeId: 'R1769713',
    name: 'Salar de Uyuni',
    country: 'Bolivia',
    category: 'Nature',
  );

  final savedJson = {'id': '1', ...draft.toRequestJson()};

  group('HttpSavedPlaceRepository', () {
    test('GET returns saved places', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/saved_places');

        return http.Response(jsonEncode([savedJson]), 200);
      });

      final repository = HttpSavedPlaceRepository(client);

      final result = await repository.getAll();

      expect(result.length, 1);
      expect(result.first.name, 'Salar de Uyuni');

      client.close();
    });

    test('POST creates a place', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');

        final body = jsonDecode(request.body) as Map<String, dynamic>;

        expect(body['placeId'], 'R1769713');

        return http.Response(jsonEncode(savedJson), 201);
      });

      final repository = HttpSavedPlaceRepository(client);

      final created = await repository.create(draft);

      expect(created.id, '1');
      expect(created.placeId, 'R1769713');

      client.close();
    });

    test('PUT updates a place', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/v1/saved_places/1');

        return http.Response(
          jsonEncode({...savedJson, 'status': 'visited'}),
          200,
        );
      });

      final repository = HttpSavedPlaceRepository(client);

      final updated = await repository.update(
        const SavedPlace(
          id: '1',
          placeId: 'R1769713',
          name: 'Salar de Uyuni',
          country: 'Bolivia',
          category: 'Nature',
          status: 'visited',
        ),
      );

      expect(updated.status, 'visited');

      client.close();
    });

    test('DELETE removes a place', () async {
      final client = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/api/v1/saved_places/1');

        return http.Response('', 200);
      });

      final repository = HttpSavedPlaceRepository(client);

      await repository.deleteById('1');

      client.close();
    });
  });
}
