import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/opentripmap_location.dart';
import '../models/opentripmap_place.dart';
import 'opentripmap_source.dart';

class OpenTripMapRepository implements OpenTripMapSource {
  OpenTripMapRepository(this._api, {required this.apiKey});

  final ApiClient _api;
  final String apiKey;

  @override
  Future<OpenTripMapLocation> getLocationByName(String name) async {
    final queryName = resolveDestinationQuery(name);

    if (queryName.length < 2) {
      throw const BadResponseException('Enter a city or country name');
    }

    final response = await _api.get(
      '/0.1/en/places/geoname',
      query: {'name': queryName, 'apikey': apiKey},
    );

    if (response is! Map<String, dynamic>) {
      throw const BadResponseException('Invalid location response');
    }

    final status = response['status'];

    if (status != null && status != 'OK') {
      throw const NotFoundException();
    }

    try {
      return OpenTripMapLocation.fromJson(response);
    } on FormatException {
      throw const BadResponseException('Location coordinates are missing');
    } on TypeError {
      throw const BadResponseException('Invalid location data');
    }
  }

  @override
  Future<List<OpenTripMapPlace>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int radius = 10000,
    String kinds = 'natural',
    String? name,
  }) async {
    final query = <String, String>{
      'radius': radius.toString(),
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'kinds': kinds,
      'format': 'json',
      'limit': '30',
      'apikey': apiKey,
    };

    if (name != null && name.trim().length >= 3) {
      query['name'] = name.trim();
    }

    try {
      final response = await _api.get('/0.1/en/places/radius', query: query);

      final items = response as List<dynamic>;

      return items
          .map(
            (item) => OpenTripMapPlace.fromJson(item as Map<String, dynamic>),
          )
          .where((place) => place.hasName)
          .toList(growable: false);
    } on TypeError {
      throw const BadResponseException('OpenTripMap places: invalid JSON');
    } on FormatException {
      throw const BadResponseException('OpenTripMap places: invalid format');
    }
  }

  @override
  Future<Map<String, dynamic>> getPlaceDetails(String xid) async {
    try {
      final response = await _api.get(
        '/0.1/en/places/xid/${Uri.encodeComponent(xid)}',
        query: {'apikey': apiKey},
      );

      return response as Map<String, dynamic>;
    } on TypeError {
      throw const BadResponseException('OpenTripMap details: invalid JSON');
    }
  }
}
