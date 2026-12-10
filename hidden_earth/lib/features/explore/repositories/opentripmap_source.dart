import '../models/opentripmap_location.dart';
import '../models/opentripmap_place.dart';

abstract interface class OpenTripMapSource {
  Future<OpenTripMapLocation> getLocationByName(String name);

  Future<List<OpenTripMapPlace>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int radius = 10000,
    String kinds = 'natural',
    String? name,
  });

  Future<Map<String, dynamic>> getPlaceDetails(String xid);
}

/// Optional metadata exposed by sources with an offline fallback.
abstract interface class CacheAwareOpenTripMapSource {
  bool get lastResponseWasCached;
  DateTime? get lastCachedAt;
}
