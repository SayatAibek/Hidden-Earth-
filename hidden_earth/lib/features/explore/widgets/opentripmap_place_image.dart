import 'package:flutter/material.dart';

import '../repositories/opentripmap_source.dart';

class OpenTripMapPlaceImage extends StatelessWidget {
  const OpenTripMapPlaceImage({
    super.key,
    required this.xid,
    required this.source,
    this.regionKey = '',
    this.placeName = '',
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.width = 96,
    this.height = 96,
    this.radius = 12,
  });

  final String xid;
  final OpenTripMapSource source;
  final String regionKey;
  final String placeName;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final double width;
  final double height;
  final double radius;

  static const _photos = <String, String>{
    'uyuni': 'assets/places/uyuni.jpg',
    'cappadocia': 'assets/places/cappadocia.jpg',
    'antelope': 'assets/places/antelope.jpg',
    'almaty': 'assets/places/almaty.jpg',
    'kyoto': 'assets/places/kyoto.jpg',
    'reykjavik': 'assets/places/reykjavik.jpg',
    'paris': 'assets/places/paris.jpg',
    'rome': 'assets/places/rome.jpg',
  };

  String? _fromText(String value) {
    final text = value.toLowerCase();

    if (text.contains('uyuni') || text.contains('salar')) {
      return 'uyuni';
    }
    if (text.contains('cappadocia') ||
        text.contains('goreme') ||
        text.contains('göreme')) {
      return 'cappadocia';
    }
    if (text.contains('antelope')) return 'antelope';
    if (text.contains('almaty')) return 'almaty';
    if (text.contains('kyoto')) return 'kyoto';

    if (text.contains('reykjavik') || text.contains('reykjavík')) {
      return 'reykjavik';
    }
    if (text.contains('paris')) return 'paris';
    if (text.contains('rome') || text.contains('roma')) {
      return 'rome';
    }

    return null;
  }

  String? _fromCoordinates() {
    final lat = latitude;
    final lon = longitude;

    if (lat == null || lon == null) return null;

    if (lat >= -21 && lat <= -19.3 && lon >= -68.5 && lon <= -66.5) {
      return 'uyuni';
    }
    if (lat >= 37.8 && lat <= 39.4 && lon >= 33.8 && lon <= 35.8) {
      return 'cappadocia';
    }
    if (lat >= 36.2 && lat <= 37.5 && lon >= -112.5 && lon <= -110.7) {
      return 'antelope';
    }
    if (lat >= 42.7 && lat <= 43.7 && lon >= 76 && lon <= 78) {
      return 'almaty';
    }
    if (lat >= 34.4 && lat <= 35.6 && lon >= 135.2 && lon <= 136.4) {
      return 'kyoto';
    }
    if (lat >= 63.8 && lat <= 64.6 && lon >= -22.5 && lon <= -21) {
      return 'reykjavik';
    }
    if (lat >= 48.55 && lat <= 49.15 && lon >= 1.9 && lon <= 2.9) {
      return 'paris';
    }
    if (lat >= 41.6 && lat <= 42.2 && lon >= 12 && lon <= 13) {
      return 'rome';
    }

    return null;
  }

  String? _region() {
    return _fromText(regionKey) ?? _fromText(placeName) ?? _fromCoordinates();
  }

  String? _validUrl() {
    final url = imageUrl?.trim();

    if (url == null || url.isEmpty) return null;

    final uri = Uri.tryParse(url);

    if (uri == null || !uri.hasAuthority) return null;

    if (uri.scheme != 'https' && uri.scheme != 'http') {
      return null;
    }

    return url;
  }

  Widget _placeholder(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: Icon(
          Icons.landscape_outlined,
          size: 38,
          color: colors.onPrimaryContainer,
        ),
      ),
    );
  }

  Widget _regionPhoto(BuildContext context, String path) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _placeholder(context);
          },
        ),
        Positioned(
          bottom: 3,
          right: 3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                'Region photo',
                style: TextStyle(color: Colors.white, fontSize: 9),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fallback(BuildContext context) {
    final region = _region();
    final path = region == null ? null : _photos[region];

    if (path == null) return _placeholder(context);

    return _regionPhoto(context, path);
  }

  @override
  Widget build(BuildContext context) {
    final url = _validUrl();

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: url == null
            ? _fallback(context)
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _fallback(context);
                },
              ),
      ),
    );
  }
}
