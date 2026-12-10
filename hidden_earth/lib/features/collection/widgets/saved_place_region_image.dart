import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../explore/repositories/opentripmap_source.dart';
import '../models/saved_place.dart';

class SavedPlaceRegionImage extends StatefulWidget {
  const SavedPlaceRegionImage({
    super.key,
    required this.place,
    required this.placeholder,
    this.width = 76,
    this.height = 96,
  });

  final SavedPlace place;
  final Widget placeholder;
  final double width;
  final double height;

  @override
  State<SavedPlaceRegionImage> createState() => _SavedPlaceRegionImageState();
}

class _SavedPlaceRegionImageState extends State<SavedPlaceRegionImage> {
  static final Map<String, String> _knownRegions = {};

  static const _locations = <String, (double, double, double)>{
    'uyuni': (-20.1338, -67.4891, 30),
    'cappadocia': (38.64306, 34.82889, 35),
    'antelope': (36.89755, -111.36576, 25),
    'almaty': (43.2389, 76.8897, 55),
    'kyoto': (35.0116, 135.7681, 40),
    'reykjavik': (64.1466, -21.9426, 40),
    'paris': (48.8566, 2.3522, 35),
    'rome': (41.9028, 12.4964, 35),
  };

  Future<String?>? _regionFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _regionFuture ??= _resolveRegion();
  }

  @override
  void didUpdateWidget(SavedPlaceRegionImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.place.placeId != widget.place.placeId ||
        oldWidget.place.name != widget.place.name) {
      _regionFuture = _resolveRegion();
    }
  }

  String? _fromName() {
    final text =
        '${widget.place.name} ${widget.place.country} '
                '${widget.place.placeId}'
            .toLowerCase();

    if (text.contains('uyuni') || text.contains('salar')) {
      return 'uyuni';
    }

    if (text.contains('goreme') ||
        text.contains('göreme') ||
        text.contains('cappadocia')) {
      return 'cappadocia';
    }

    if (text.contains('antelope')) {
      return 'antelope';
    }

    if (text.contains('almaty') || text.contains('kok tobe')) {
      return 'almaty';
    }

    if (text.contains('kyoto') || text.contains('arashiyama')) {
      return 'kyoto';
    }

    if (text.contains('reykjavik') || text.contains('reykjavík')) {
      return 'reykjavik';
    }

    if (text.contains('paris')) {
      return 'paris';
    }

    if (text.contains('rome') || text.contains('roma')) {
      return 'rome';
    }

    return null;
  }

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371.0;
    const radians = math.pi / 180;

    final aLat = (lat2 - lat1) * radians;
    final aLon = (lon2 - lon1) * radians;

    final value =
        math.pow(math.sin(aLat / 2), 2) +
        math.cos(lat1 * radians) *
            math.cos(lat2 * radians) *
            math.pow(math.sin(aLon / 2), 2);

    final angle = 2 * math.asin(math.sqrt(value.toDouble().clamp(0.0, 1.0)));

    return earthRadius * angle;
  }

  String? _fromCoordinates(Map<String, dynamic> details) {
    final point = details['point'];

    if (point is! Map) {
      return null;
    }

    final lat = point['lat'];
    final lon = point['lon'];

    if (lat is! num || lon is! num) {
      return null;
    }

    String? closest;
    var shortest = double.infinity;

    for (final entry in _locations.entries) {
      final (regionLat, regionLon, maxDistance) = entry.value;

      final distance = _distanceKm(
        lat.toDouble(),
        lon.toDouble(),
        regionLat,
        regionLon,
      );

      if (distance <= maxDistance && distance < shortest) {
        shortest = distance;
        closest = entry.key;
      }
    }

    return closest;
  }

  Future<String?> _resolveRegion() async {
    final xid = widget.place.placeId.trim();

    final known = _knownRegions[xid];

    if (known != null) {
      return known;
    }

    final named = _fromName();

    if (named != null) {
      if (xid.isNotEmpty) {
        _knownRegions[xid] = named;
      }
      return named;
    }

    if (xid.isEmpty) {
      return null;
    }

    OpenTripMapSource source;

    try {
      source = context.read<OpenTripMapSource>();
    } on ProviderNotFoundException {
      return null;
    }

    try {
      final details = await source.getPlaceDetails(xid);
      final region = _fromCoordinates(details);

      if (region != null) {
        _knownRegions[xid] = region;
      }

      return region;
    } catch (error) {
      return null;
    }
  }

  Widget _regionPhoto(String region) {
    final path = 'assets/places/$region.jpg';

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return widget.placeholder;
          },
        ),
        Positioned(
          right: 2,
          bottom: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              child: Text(
                'Region photo',
                style: TextStyle(color: Colors.white, fontSize: 8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _photoContent(String? region) {
    if (region != null) {
      return _regionPhoto(region);
    }

    final url = widget.place.imageUrl.trim();
    final uri = Uri.tryParse(url);

    if (uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'https' || uri.scheme == 'http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return widget.placeholder;
        },
      );
    }

    return widget.placeholder;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: FutureBuilder<String?>(
          future: _regionFuture,
          builder: (context, snapshot) {
            return _photoContent(snapshot.data ?? _fromName());
          },
        ),
      ),
    );
  }
}
