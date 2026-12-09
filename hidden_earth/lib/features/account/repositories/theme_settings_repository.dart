import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ThemeSettingsRepository {
  Future<ThemeMode> readThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);

  Future<String> readDefaultDestination();

  Future<void> saveDefaultDestination(String regionName);
}

class SharedPrefsThemeSettingsRepository implements ThemeSettingsRepository {
  SharedPrefsThemeSettingsRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const String _themeKey = 'hidden_earth_theme_mode';

  static const String _destinationKey = 'hidden_earth_default_destination';

  @override
  Future<ThemeMode> readThemeMode() async {
    final value = await _prefs.getString(_themeKey);

    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
  }

  @override
  Future<String> readDefaultDestination() async {
    return await _prefs.getString(_destinationKey) ?? 'uyuni';
  }

  @override
  Future<void> saveDefaultDestination(String regionName) async {
    await _prefs.setString(_destinationKey, regionName);
  }
}
