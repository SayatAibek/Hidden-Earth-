import 'dart:async';
import 'dart:convert';

import '../../../core/api/api_exception.dart';
import '../../../core/cache/offline_cache_store.dart';
import '../models/opentripmap_location.dart';
import '../models/opentripmap_place.dart';
import 'opentripmap_source.dart';

class CachedOpenTripMapSource
    implements OpenTripMapSource, CacheAwareOpenTripMapSource {
  CachedOpenTripMapSource(this._remote, this._cache);

  final OpenTripMapSource _remote;
  final OfflineCacheStore _cache;

  bool _lastResponseWasCached = false;
  DateTime? _lastCachedAt;

  @override
  bool get lastResponseWasCached => _lastResponseWasCached;

  @override
  DateTime? get lastCachedAt => _lastCachedAt;

  Future<T> _loadWithCache<T>({
    required String key,
    required Future<T> Function() fetch,
    required Object? Function(T value) encode,
    required T Function(Object? value) decode,
  }) async {
    // The status always describes the most recently completed call.
    _lastResponseWasCached = false;
    _lastCachedAt = null;

    try {
      final result = await fetch();

      try {
        final savedAt = DateTime.now().toUtc();

        await _cache.write(
          key,
          jsonEncode({
            'cachedAt': savedAt.toIso8601String(),
            'data': encode(result),
          }),
        );
      } catch (_) {
        // The online response is still usable
        // even if the local cache cannot be written.
      }

      return result;
    } catch (error) {
      final isConnectionError =
          error is NoConnectionException || error is TimeoutException;

      if (!isConnectionError) {
        rethrow;
      }

      String? saved;

      try {
        saved = await _cache.read(key);
      } catch (_) {
        // Continue with the original connection error.
      }

      if (saved != null) {
        try {
          final json = jsonDecode(saved);

          // Supports timestamped and older raw caches.
          if (json is Map &&
              json.containsKey('cachedAt') &&
              json.containsKey('data')) {
            final restored = decode(json['data']);

            _lastResponseWasCached = true;
            _lastCachedAt = DateTime.tryParse('${json['cachedAt']}');

            return restored;
          }

          final restored = decode(json);

          _lastResponseWasCached = true;
          _lastCachedAt = null;

          return restored;
        } catch (_) {
          // Invalid cache must not replace valid data.
        }
      }

      rethrow;
    }
  }

  @override
  Future<OpenTripMapLocation> getLocationByName(String name) {
    final normalized = resolveDestinationQuery(name).trim().toLowerCase();

    return _loadWithCache<OpenTripMapLocation>(
      key: 'location_${Uri.encodeComponent(normalized)}',
      fetch: () => _remote.getLocationByName(name),
      encode: (location) => {
        'name': location.name,
        'country': location.country,
        'lat': location.latitude,
        'lon': location.longitude,
      },
      decode: (value) =>
          OpenTripMapLocation.fromJson(Map<String, dynamic>.from(value as Map)),
    );
  }

  @override
  Future<List<OpenTripMapPlace>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int radius = 10000,
    String kinds = 'natural',
    String? name,
  }) {
    final key = [
      'nearby',
      latitude.toStringAsFixed(6),
      longitude.toStringAsFixed(6),
      radius.toString(),
      kinds,
      Uri.encodeComponent(name?.trim() ?? ''),
    ].join('_');

    return _loadWithCache<List<OpenTripMapPlace>>(
      key: key,
      fetch: () => _remote.getNearbyPlaces(
        latitude: latitude,
        longitude: longitude,
        radius: radius,
        kinds: kinds,
        name: name,
      ),
      encode: (places) => [for (final place in places) place.toJson()],
      decode: (value) {
        final items = value as List<dynamic>;

        return [
          for (final item in items)
            OpenTripMapPlace.fromJson(Map<String, dynamic>.from(item as Map)),
        ];
      },
    );
  }

  @override
  Future<Map<String, dynamic>> getPlaceDetails(String xid) {
    return _loadWithCache<Map<String, dynamic>>(
      key: 'details_${Uri.encodeComponent(xid)}',
      fetch: () => _remote.getPlaceDetails(xid),
      encode: (details) => details,
      decode: (value) => Map<String, dynamic>.from(value as Map),
    );
  }
}
