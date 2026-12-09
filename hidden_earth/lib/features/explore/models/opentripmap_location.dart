class OpenTripMapLocation {
  const OpenTripMapLocation({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String country;
  final double latitude;
  final double longitude;

  String get label => country.isEmpty ? name : '$name, $country';

  factory OpenTripMapLocation.fromJson(Map<String, dynamic> json) {
    final lat = json['lat'];
    final lon = json['lon'];

    if (lat is! num || lon is! num) {
      throw const FormatException('Invalid location coordinates');
    }

    return OpenTripMapLocation(
      name: json['name'] as String? ?? '',
      country: json['country'] as String? ?? '',
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
    );
  }
}

// Country names are converted to a representative city.
// Other queries are sent directly to OpenTripMap.
String resolveDestinationQuery(String input) {
  final text = input.trim();

  const countryCities = <String, String>{
    'kazakhstan': 'Almaty',
    'japan': 'Tokyo',
    'iceland': 'Reykjavik',
    'italy': 'Rome',
    'france': 'Paris',
    'turkey': 'Istanbul',
    'türkiye': 'Istanbul',
    'united kingdom': 'London',
    'uk': 'London',
    'united states': 'New York',
    'usa': 'New York',
    'canada': 'Toronto',
    'germany': 'Berlin',
    'spain': 'Madrid',
    'portugal': 'Lisbon',
    'switzerland': 'Zurich',
    'norway': 'Oslo',
    'sweden': 'Stockholm',
    'finland': 'Helsinki',
    'denmark': 'Copenhagen',
    'china': 'Beijing',
    'india': 'Delhi',
    'south korea': 'Seoul',
    'australia': 'Sydney',
    'new zealand': 'Auckland',
    'indonesia': 'Jakarta',
    'thailand': 'Bangkok',
    'vietnam': 'Hanoi',
    'egypt': 'Cairo',
    'morocco': 'Marrakech',
    'greece': 'Athens',
    'georgia': 'Tbilisi',
    'azerbaijan': 'Baku',
    'kyrgyzstan': 'Bishkek',
    'uzbekistan': 'Tashkent',
    'bolivia': 'La Paz',
    'peru': 'Lima',
    'mexico': 'Mexico City',
    'brazil': 'Rio de Janeiro',
    'argentina': 'Buenos Aires',
    'south africa': 'Cape Town',
    'united arab emirates': 'Dubai',
    'uae': 'Dubai',
    'singapore': 'Singapore',
    'nepal': 'Kathmandu',
  };

  return countryCities[text.toLowerCase()] ?? text;
}
