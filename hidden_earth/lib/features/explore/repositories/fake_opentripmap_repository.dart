import '../../../core/api/api_exception.dart';
import '../models/opentripmap_location.dart';
import '../models/opentripmap_place.dart';
import '../models/opentripmap_point.dart';
import 'opentripmap_source.dart';

class FakeOpenTripMapRepository implements OpenTripMapSource {
  FakeOpenTripMapRepository({this.failure});

  ApiException? failure;

  static const locations = <String, OpenTripMapLocation>{
    'almaty': OpenTripMapLocation(
      name: 'Almaty',
      country: 'KZ',
      latitude: 43.2389,
      longitude: 76.8897,
    ),
    'tokyo': OpenTripMapLocation(
      name: 'Tokyo',
      country: 'JP',
      latitude: 35.6762,
      longitude: 139.6503,
    ),
    'kyoto': OpenTripMapLocation(
      name: 'Kyoto',
      country: 'JP',
      latitude: 35.0116,
      longitude: 135.7681,
    ),
    'reykjavik': OpenTripMapLocation(
      name: 'Reykjavik',
      country: 'IS',
      latitude: 64.1466,
      longitude: -21.9426,
    ),
    'paris': OpenTripMapLocation(
      name: 'Paris',
      country: 'FR',
      latitude: 48.8566,
      longitude: 2.3522,
    ),
    'rome': OpenTripMapLocation(
      name: 'Rome',
      country: 'IT',
      latitude: 41.9028,
      longitude: 12.4964,
    ),
    'cappadocia': OpenTripMapLocation(
      name: 'Cappadocia',
      country: 'TR',
      latitude: 38.64306,
      longitude: 34.82889,
    ),
    'salar de uyuni': OpenTripMapLocation(
      name: 'Salar de Uyuni',
      country: 'BO',
      latitude: -20.1338,
      longitude: -67.4891,
    ),
    'antelope canyon': OpenTripMapLocation(
      name: 'Antelope Canyon',
      country: 'US',
      latitude: 36.89755,
      longitude: -111.36576,
    ),
  };

  static const samples = <OpenTripMapPlace>[
    OpenTripMapPlace(
      xid: 'R1769713',
      name: 'Salar de Uyuni',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: -20.200, longitude: -67.489),
      distance: 8247,
    ),
    OpenTripMapPlace(
      xid: 'FAKE_GOREME',
      name: 'Göreme Valley',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 38.644, longitude: 34.827),
      distance: 500,
    ),
    OpenTripMapPlace(
      xid: 'FAKE_LOVE',
      name: 'Love Valley',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 38.660, longitude: 34.819),
      distance: 2100,
    ),
    OpenTripMapPlace(
      xid: 'FAKE_ANTELOPE',
      name: 'Antelope Canyon',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 36.8975, longitude: -111.3658),
      distance: 100,
    ),
    OpenTripMapPlace(
      xid: 'FAKE_ALMATY',
      name: 'Kok Tobe',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 43.232, longitude: 76.977),
    ),
    OpenTripMapPlace(
      xid: 'FAKE_TOKYO',
      name: 'Ueno Park',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 35.7156, longitude: 139.7745),
    ),
    OpenTripMapPlace(
      xid: 'FAKE_KYOTO',
      name: 'Arashiyama Bamboo Grove',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 35.017, longitude: 135.672),
    ),
    OpenTripMapPlace(
      xid: 'FAKE_ICELAND',
      name: 'Öskjuhlíð',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 64.130, longitude: -21.918),
    ),
    OpenTripMapPlace(
      xid: 'FAKE_PARIS',
      name: 'Jardin du Luxembourg',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 48.8462, longitude: 2.3371),
    ),
    OpenTripMapPlace(
      xid: 'FAKE_ROME',
      name: 'Villa Borghese Gardens',
      kinds: 'natural',
      point: OpenTripMapPoint(latitude: 41.9142, longitude: 12.4922),
    ),
  ];

  @override
  Future<OpenTripMapLocation> getLocationByName(String name) async {
    if (failure != null) throw failure!;

    final normalized = resolveDestinationQuery(name).toLowerCase();

    final location = locations[normalized];

    if (location == null) {
      throw const NotFoundException();
    }

    return location;
  }

  @override
  Future<List<OpenTripMapPlace>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int radius = 10000,
    String kinds = 'natural',
    String? name,
  }) async {
    if (failure != null) throw failure!;

    final term = name?.trim().toLowerCase() ?? '';

    // Approximation for deterministic offline tests.
    final degreeRadius = radius / 90000;

    return samples
        .where((place) {
          final lat = place.latitude;
          final lon = place.longitude;

          if (lat == null || lon == null) return false;

          final inArea =
              (lat - latitude).abs() <= degreeRadius &&
              (lon - longitude).abs() <= degreeRadius;

          final nameMatches =
              term.isEmpty || place.name.toLowerCase().contains(term);

          final kindMatches = kinds.isEmpty || place.kinds.contains(kinds);

          return inArea && nameMatches && kindMatches;
        })
        .toList(growable: false);
  }

  @override
  Future<Map<String, dynamic>> getPlaceDetails(String xid) async {
    if (failure != null) throw failure!;

    for (final place in samples) {
      if (place.xid == xid) {
        return {
          ...place.toJson(),
          'info': {'descr': '${place.name} is a remarkable place.'},
        };
      }
    }

    throw const NotFoundException();
  }
}
