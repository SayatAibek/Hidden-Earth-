import 'package:flutter/foundation.dart';

import '../models/saved_place.dart';
import '../repositories/saved_place_repository.dart';

import '../../../core/api/api_error_message.dart';

class CollectionNotifier extends ChangeNotifier {
  CollectionNotifier(this._repository);

  final SavedPlaceRepository _repository;

  List<SavedPlace> _places = [];
  bool _isLoading = false;
  bool _isBusy = false;
  bool _hasLoaded = false;
  String? _error;

  List<SavedPlace> get places => List.unmodifiable(_places);

  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  bool get isEmpty => _hasLoaded && !_isLoading && _places.isEmpty;

  bool isSaved(String placeId) {
    return _places.any((place) => place.placeId == placeId);
  }

  String _message(Object error) {
    return apiErrorMessage(error);
  }

  Future<void> load() async {
    if (_isLoading || _isBusy) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _places = await _repository.getAll();
      _hasLoaded = true;
    } catch (error) {
      _error = _message(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> savePlace(SavedPlace draft) async {
    if (_isBusy) return false;

    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      // Refresh before saving to avoid duplicates
      // already stored in MockAPI.
      _places = await _repository.getAll();
      _hasLoaded = true;

      if (isSaved(draft.placeId)) {
        _error = 'This place is already saved.';
        return false;
      }

      final created = await _repository.create(draft);

      _places = [created, ..._places];
      return true;
    } catch (error) {
      _error = _message(error);
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> updatePlace(SavedPlace place) async {
    if (_isBusy) return false;

    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _repository.update(place);

      _places = [
        for (final item in _places)
          if (item.id == updated.id) updated else item,
      ];

      return true;
    } catch (error) {
      _error = _message(error);
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> deletePlace(String id) async {
    if (_isBusy) return false;

    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteById(id);

      _places = _places.where((place) => place.id != id).toList();

      return true;
    } catch (error) {
      _error = _message(error);
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
