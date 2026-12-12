import 'package:flutter/material.dart';

import '../repositories/opentripmap_source.dart';

class OpenTripMapPlaceImage extends StatefulWidget {
  const OpenTripMapPlaceImage({
    super.key,
    required this.xid,
    this.source,
    this.regionKey,
    this.placeName,
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.width,
    this.height,
    this.radius = 16,
    this.fit = BoxFit.cover,
  });

  final String xid;
  final OpenTripMapSource? source;
  final String? regionKey;
  final String? placeName;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  @override
  State<OpenTripMapPlaceImage> createState() => _OpenTripMapPlaceImageState();
}

class _OpenTripMapPlaceImageState extends State<OpenTripMapPlaceImage> {
  late Future<String?> _imageFuture;

  @override
  void initState() {
    super.initState();

    _imageFuture = _loadImage();
  }

  @override
  void didUpdateWidget(covariant OpenTripMapPlaceImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.xid != widget.xid ||
        oldWidget.imageUrl != widget.imageUrl ||
        oldWidget.source != widget.source) {
      _imageFuture = _loadImage();
    }
  }

  // ---------------- LOAD IMAGE ----------------

  Future<String?> _loadImage() async {
    final existingImage = widget.imageUrl?.trim();

    if (existingImage != null &&
        existingImage.isNotEmpty &&
        _isValidUrl(existingImage)) {
      return existingImage;
    }

    final source = widget.source;

    if (source == null || widget.xid.trim().isEmpty) {
      return null;
    }

    try {
      final details = await source.getPlaceDetails(widget.xid);

      // OpenTripMap preview image
      final preview = details['preview'];

      if (preview is Map) {
        final previewSource = preview['source'];

        if (previewSource is String &&
            previewSource.trim().isNotEmpty &&
            _isValidUrl(previewSource.trim())) {
          return previewSource.trim();
        }
      }

      // OpenTripMap original image
      final image = details['image'];

      if (image is String &&
          image.trim().isNotEmpty &&
          _isValidUrl(image.trim())) {
        return image.trim();
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  // ---------------- URL VALIDATION ----------------

  bool _isValidUrl(String value) {
    final uri = Uri.tryParse(value);

    if (uri == null) {
      return false;
    }

    return (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  // ---------------- LOCAL IMAGE ----------------

  String? _getLocalImage() {
    final region = widget.regionKey?.toLowerCase().trim() ?? '';

    final place = widget.placeName?.toLowerCase().trim() ?? '';

    final text = '$region $place';

    if (text.contains('almaty') || text.contains('алматы')) {
      return 'assets/places/almaty.jpg';
    }

    if (text.contains('uyuni') || text.contains('bolivia')) {
      return 'assets/places/uyuni.jpg';
    }

    if (text.contains('cappadocia') || text.contains('kapadokya')) {
      return 'assets/places/cappadocia.jpg';
    }

    if (text.contains('antelope')) {
      return 'assets/places/antelope.jpg';
    }

    if (text.contains('kyoto')) {
      return 'assets/places/kyoto.jpg';
    }

    if (text.contains('reykjavik') || text.contains('iceland')) {
      return 'assets/places/reykjavik.jpg';
    }

    if (text.contains('paris')) {
      return 'assets/places/paris.jpg';
    }

    if (text.contains('rome') || text.contains('roma')) {
      return 'assets/places/rome.jpg';
    }

    return null;
  }

  // ---------------- PLACEHOLDER ----------------

  Widget _placeholder() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: widget.width,
      height: widget.height,

      color: colors.primaryContainer,

      alignment: Alignment.center,

      child: Icon(Icons.landscape_outlined, size: 46, color: colors.primary),
    );
  }

  // ---------------- FALLBACK IMAGE ----------------

  Widget _fallbackImage() {
    final localImage = _getLocalImage();

    if (localImage == null) {
      return _placeholder();
    }

    return Image.asset(
      localImage,

      width: widget.width,
      height: widget.height,

      fit: widget.fit,

      semanticLabel: widget.placeName,

      errorBuilder: (context, error, stackTrace) {
        return _placeholder();
      },
    );
  }

  // ---------------- LOADING ----------------

  Widget _loading() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: widget.width,
      height: widget.height,

      color: colors.primaryContainer,

      alignment: Alignment.center,

      child: SizedBox(
        width: 25,
        height: 25,

        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: colors.primary,
        ),
      ),
    );
  }

  // ---------------- NETWORK IMAGE ----------------

  Widget _networkImage(String url) {
    return Image.network(
      url,

      width: widget.width,
      height: widget.height,

      fit: widget.fit,

      semanticLabel: widget.placeName,

      filterQuality: FilterQuality.medium,

      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return _loading();
      },

      errorBuilder: (context, error, stackTrace) {
        return _fallbackImage();
      },
    );
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),

      child: SizedBox(
        width: widget.width,
        height: widget.height,

        child: FutureBuilder<String?>(
          future: _imageFuture,

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _loading();
            }

            if (snapshot.hasError) {
              return _fallbackImage();
            }

            final imageUrl = snapshot.data;

            if (imageUrl == null || imageUrl.trim().isEmpty) {
              return _fallbackImage();
            }

            return _networkImage(imageUrl);
          },
        ),
      ),
    );
  }
}
