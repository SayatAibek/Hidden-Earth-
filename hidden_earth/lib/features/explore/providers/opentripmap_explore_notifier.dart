import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/opentripmap_place.dart';
import '../repositories/opentripmap_source.dart';

enum ExploreRegion {
  uyuni,
  cappadocia,
  antelope,
  almaty,
  kyoto,
  reykjavik,
  paris,
  rome,
}

extension ExploreRegionData on ExploreRegion {
  String get title => switch (this) {
    ExploreRegion.uyuni => 'Salar de Uyuni',
    ExploreRegion.cappadocia => 'Cappadocia',
    ExploreRegion.antelope => 'Antelope Canyon',
    ExploreRegion.almaty => 'Almaty',
    ExploreRegion.kyoto => 'Kyoto',
    ExploreRegion.reykjavik => 'Reykjavik',
    ExploreRegion.paris => 'Paris',
    ExploreRegion.rome => 'Rome',
  };

  double get latitude => switch (this) {
    ExploreRegion.uyuni => -20.1338,
    ExploreRegion.cappadocia => 38.64306,
    ExploreRegion.antelope => 36.89755,
    ExploreRegion.almaty => 43.2389,
    ExploreRegion.kyoto => 35.0116,
    ExploreRegion.reykjavik => 64.1466,
    ExploreRegion.paris => 48.8566,
    ExploreRegion.rome => 41.9028,
  };

  double get longitude => switch (this) {
    ExploreRegion.uyuni => -67.4891,
    ExploreRegion.cappadocia => 34.82889,
    ExploreRegion.antelope => -111.36576,
    ExploreRegion.almaty => 76.8897,
    ExploreRegion.kyoto => 135.7681,
    ExploreRegion.reykjavik => -21.9426,
    ExploreRegion.paris => 2.3522,
    ExploreRegion.rome => 12.4964,
  };

  int get radius => switch (this) {
    ExploreRegion.uyuni => 10000,
    ExploreRegion.cappadocia => 15000,
    ExploreRegion.antelope => 12000,
    ExploreRegion.almaty => 25000,
    ExploreRegion.kyoto => 20000,
    ExploreRegion.reykjavik => 20000,
    ExploreRegion.paris => 20000,
    ExploreRegion.rome => 18000,
  };
}

class OpenTripMapExploreNotifier extends ChangeNotifier {
  OpenTripMapExploreNotifier(
    this._repository, {
    ExploreRegion initialRegion = ExploreRegion.uyuni,
  }) : _region = initialRegion,
       _locationLabel = initialRegion.title,
       _latitude = initialRegion.latitude,
       _longitude = initialRegion.longitude,
       _radius = initialRegion.radius;

  final OpenTripMapSource _repository;

  List<OpenTripMapPlace> _places = [];
  bool _isLoading = false;
  ApiException? _error;

  bool _isStale = false;
  DateTime? _cacheSavedAt;

  ExploreRegion? _region;
  String _locationLabel;
  double _latitude;
  double _longitude;
  int _radius;

  String _query = '';
  String? _lastLocationInput;

  int _requestId = 0;
  bool _disposed = false;

  List<OpenTripMapPlace> get places => List.unmodifiable(_places);

  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  String get query => _query;

  bool get isStale => _isStale;
  DateTime? get cacheSavedAt => _cacheSavedAt;

  ExploreRegion? get region => _region;
  String get locationLabel => _locationLabel;

  bool get isEmpty => !_isLoading && _error == null && _places.isEmpty;

  // Safely obtains cache metadata only if the repository
  // supports offline cache status.
  CacheAwareOpenTripMapSource? get _cacheSource => switch (_repository) {
    CacheAwareOpenTripMapSource cached => cached,
    _ => null,
  };

  int _beginRequest() {
    final id = ++_requestId;

    _isLoading = true;
    _error = null;
    _isStale = false;
    _cacheSavedAt = null;
    _places = [];

    notifyListeners();

    return id;
  }

  void _readCacheStatus({
    bool earlierCallWasCached = false,
    DateTime? earlierCacheSavedAt,
  }) {
    final cache = _cacheSource;

    if (cache == null) return;

    _isStale = earlierCallWasCached || cache.lastResponseWasCached;

    if (!_isStale) {
      _cacheSavedAt = null;
      return;
    }

    final first = earlierCallWasCached ? earlierCacheSavedAt : null;

    final second = cache.lastResponseWasCached ? cache.lastCachedAt : null;

    if (first == null) {
      _cacheSavedAt = second;
    } else if (second == null) {
      _cacheSavedAt = first;
    } else {
      _cacheSavedAt = first.isBefore(second) ? first : second;
    }
  }

  bool _isCurrent(int id) {
    return !_disposed && id == _requestId;
  }

  void _endRequest(int id) {
    if (_isCurrent(id)) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectRegion(ExploreRegion region) async {
    _region = region;
    _locationLabel = region.title;
    _latitude = region.latitude;
    _longitude = region.longitude;
    _radius = region.radius;

    _lastLocationInput = null;

    await search('');
  }

  Future<void> search(String text) async {
    _query = text.trim();
    final id = _beginRequest();

    try {
      if (_query.isNotEmpty && _query.length < 3) {
        throw const BadResponseException('Enter at least 3 characters');
      }

      final result = await _repository.getNearbyPlaces(
        latitude: _latitude,
        longitude: _longitude,
        radius: _radius,
        kinds: 'natural',
        name: _query.isEmpty ? null : _query,
      );

      if (!_isCurrent(id)) return;

      _places = result;
      _readCacheStatus();
    } on ApiException catch (exception) {
      if (!_isCurrent(id)) return;

      _error = exception;
    } finally {
      _endRequest(id);
    }
  }

  Future<void> searchLocation(String input) async {
    final text = input.trim();

    if (text.isEmpty) {
      return search('');
    }

    _lastLocationInput = text;
    _query = '';

    final id = _beginRequest();

    try {
      final location = await _repository.getLocationByName(text);

      if (!_isCurrent(id)) return;

      // Capture the first API call's cache status
      // before the second API call overwrites it.
      final cache = _cacheSource;

      final locationWasCached = cache?.lastResponseWasCached ?? false;

      final locationCacheDate = cache?.lastCachedAt;

      _region = null;
      _locationLabel = location.label;
      _latitude = location.latitude;
      _longitude = location.longitude;
      _radius = 20000;

      final result = await _repository.getNearbyPlaces(
        latitude: _latitude,
        longitude: _longitude,
        radius: _radius,
        kinds: 'natural',
      );

      if (!_isCurrent(id)) return;

      _places = result;

      _readCacheStatus(
        earlierCallWasCached: locationWasCached,
        earlierCacheSavedAt: locationCacheDate,
      );
    } on ApiException catch (exception) {
      if (!_isCurrent(id)) return;

      _error = exception;
    } finally {
      _endRequest(id);
    }
  }

  Future<void> retry() {
    final lastLocation = _lastLocationInput;

    if (lastLocation != null) {
      return searchLocation(lastLocation);
    }

    return search(_query);
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;
    super.dispose();
  }
}
