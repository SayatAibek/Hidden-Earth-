import 'saved_place.dart';

class EnrichedSavedPlace {
  const EnrichedSavedPlace._({
    required this.saved,
    required this.title,
    required this.country,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
  });

  // Data saved by the user in MockAPI.
  final SavedPlace saved;

  // Data obtained from OpenTripMap.
  final String title;
  final String country;
  final String category;
  final String description;
  final String imageUrl;
  final double? latitude;
  final double? longitude;

  static String _text(Object? value) {
    return value is String ? value.trim() : '';
  }

  static Map<String, dynamic> _map(Object? value) {
    return value is Map<String, dynamic> ? value : <String, dynamic>{};
  }

  static double? _number(Object? value) {
    return value is num ? value.toDouble() : null;
  }

  // JOIN: MockAPI placeId = OpenTripMap xid.
  factory EnrichedSavedPlace.join({
    required SavedPlace saved,
    required Map<String, dynamic> details,
  }) {
    final xid = _text(details['xid']);

    if (xid.isNotEmpty && xid != saved.placeId) {
      throw const FormatException(
        'OpenTripMap XID does not match saved placeId',
      );
    }

    final address = _map(details['address']);
    final point = _map(details['point']);
    final preview = _map(details['preview']);
    final wiki = _map(details['wikipedia_extracts']);

    final liveName = _text(details['name']);
    final liveCountry = _text(address['country']);
    final liveImage = _text(preview['source']);
    final liveDescription = _text(wiki['text']);
    final kinds = _text(details['kinds']);

    String liveCategory = saved.category;

    if (kinds.contains('natural')) {
      liveCategory = 'Nature';
    } else if (kinds.contains('historic')) {
      liveCategory = 'Historical';
    } else if (kinds.contains('cultural')) {
      liveCategory = 'Culture';
    }

    return EnrichedSavedPlace._(
      saved: saved,
      title: liveName.isNotEmpty ? liveName : saved.name,
      country: liveCountry.isNotEmpty ? liveCountry : saved.country,
      category: liveCategory,
      description: liveDescription,
      imageUrl: liveImage.isNotEmpty ? liveImage : saved.imageUrl,
      latitude: _number(point['lat']),
      longitude: _number(point['lon']),
    );
  }
}
