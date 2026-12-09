class OpenTripMapPoint {
  const OpenTripMapPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  factory OpenTripMapPoint.fromJson(Map<String, dynamic> json) {
    return OpenTripMapPoint(
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lon'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {'lat': latitude, 'lon': longitude};

  OpenTripMapPoint copyWith({double? latitude, double? longitude}) {
    return OpenTripMapPoint(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
