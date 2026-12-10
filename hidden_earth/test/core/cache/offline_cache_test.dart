import 'package:flutter_test/flutter_test.dart';

import 'package:hidden_earth/core/api/api_exception.dart';
import 'package:hidden_earth/core/cache/offline_cache_store.dart';
import 'package:hidden_earth/features/explore/repositories/cached_opentripmap_source.dart';
import 'package:hidden_earth/features/explore/repositories/fake_opentripmap_repository.dart';

class MemoryOfflineCacheStore implements OfflineCacheStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }
}

void main() {
  group('Offline Cache', () {
    late FakeOpenTripMapRepository remote;
    late CachedOpenTripMapSource repository;

    setUp(() {
      remote = FakeOpenTripMapRepository();

      repository = CachedOpenTripMapSource(remote, MemoryOfflineCacheStore());
    });

    test('loads places online', () async {
      final places = await repository.getNearbyPlaces(
        latitude: -20.1338,
        longitude: -67.4891,
      );

      expect(places, isNotEmpty);
      expect(places.first.name, 'Salar de Uyuni');
      expect(repository.lastResponseWasCached, isFalse);
    });

    test('returns cached places without internet', () async {
      await repository.getNearbyPlaces(latitude: -20.1338, longitude: -67.4891);

      remote.failure = const NoConnectionException();

      final places = await repository.getNearbyPlaces(
        latitude: -20.1338,
        longitude: -67.4891,
      );

      expect(places, isNotEmpty);
      expect(places.first.name, 'Salar de Uyuni');

      expect(repository.lastResponseWasCached, isTrue);
      expect(repository.lastCachedAt, isNotNull);
    });

    test('restores city coordinates offline', () async {
      await repository.getLocationByName('Japan');

      remote.failure = const NoConnectionException();

      final location = await repository.getLocationByName('Japan');

      expect(location.name, 'Tokyo');
      expect(location.country, 'JP');
    });

    test('restores cached place details', () async {
      await repository.getPlaceDetails('R1769713');

      remote.failure = const NoConnectionException();

      final details = await repository.getPlaceDetails('R1769713');

      expect(details['name'], 'Salar de Uyuni');
    });

    test('returns to online state after retry succeeds', () async {
      await repository.getNearbyPlaces(latitude: -20.1338, longitude: -67.4891);

      remote.failure = const NoConnectionException();

      await repository.getNearbyPlaces(latitude: -20.1338, longitude: -67.4891);

      expect(repository.lastResponseWasCached, isTrue);

      remote.failure = null;

      await repository.getNearbyPlaces(latitude: -20.1338, longitude: -67.4891);

      expect(repository.lastResponseWasCached, isFalse);
      expect(repository.lastCachedAt, isNull);
    });

    test('throws when nothing is cached', () async {
      remote.failure = const NoConnectionException();

      await expectLater(
        repository.getNearbyPlaces(latitude: 0, longitude: 0),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
}
