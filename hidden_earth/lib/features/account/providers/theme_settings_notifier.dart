import 'package:flutter/material.dart';

import '../repositories/theme_settings_repository.dart';

class ThemeSettingsNotifier extends ChangeNotifier {
  ThemeSettingsNotifier(this._repository);

  final ThemeSettingsRepository _repository;

  ThemeMode _themeMode = ThemeMode.system;
  String _defaultDestination = 'uyuni';

  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  ThemeMode get themeMode => _themeMode;

  String get defaultDestination => _defaultDestination;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _themeMode = await _repository.readThemeMode();

      _defaultDestination = await _repository.readDefaultDestination();
    } catch (_) {
      _error = 'Could not load settings.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> setThemeMode(ThemeMode mode) async {
    if (_isSaving || _isLoading) return false;

    if (_themeMode == mode) return true;

    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.saveThemeMode(mode);
      _themeMode = mode;
      return true;
    } catch (_) {
      _error = 'Could not save theme settings.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> setDefaultDestination(String regionName) async {
    if (_isSaving || _isLoading) return false;

    if (regionName.isEmpty) return false;

    if (_defaultDestination == regionName) {
      return true;
    }

    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.saveDefaultDestination(regionName);

      _defaultDestination = regionName;
      return true;
    } catch (_) {
      _error = 'Could not save default destination.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
