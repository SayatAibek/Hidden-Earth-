import 'opentripmap_point.dart';

class OpenTripMapPlace {
  const OpenTripMapPlace({
    required this.xid,
    required this.name,
    required this.kinds,
    this.point,
    this.distance,
  });

  final String xid;
  final String name;
  final String kinds;
  final OpenTripMapPoint? point;
  final double? distance;

  double? get latitude => point?.latitude;
  double? get longitude => point?.longitude;

  bool get hasName => name.trim().isNotEmpty;

  String get category {
    if (kinds.contains('natural')) {
      return 'Nature';
    }
    if (kinds.contains('historic')) {
      return 'Historical';
    }
    if (kinds.contains('cultural')) {
      return 'Culture';
    }
    return 'Interesting Place';
  }

  factory OpenTripMapPlace.fromJson(Map<String, dynamic> json) {
    final pointJson = json['point'];

    return OpenTripMapPlace(
      xid: json['xid'] as String,
      name: json['name'] as String? ?? '',
      kinds: json['kinds'] as String? ?? '',
      point: pointJson == null
          ? null
          : OpenTripMapPoint.fromJson(pointJson as Map<String, dynamic>),
      distance: (json['dist'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'xid': xid,
    'name': name,
    'kinds': kinds,
    'point': point?.toJson(),
    'dist': distance,
  };

  OpenTripMapPlace copyWith({
    String? xid,
    String? name,
    String? kinds,
    OpenTripMapPoint? point,
    double? distance,
  }) {
    return OpenTripMapPlace(
      xid: xid ?? this.xid,
      name: name ?? this.name,
      kinds: kinds ?? this.kinds,
      point: point ?? this.point,
      distance: distance ?? this.distance,
    );
  }
}
