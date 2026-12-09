import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hidden_earth/features/account/providers/theme_settings_notifier.dart';
import 'package:hidden_earth/features/account/repositories/theme_settings_repository.dart';

class FakeThemeSettingsRepository implements ThemeSettingsRepository {
  ThemeMode storedMode = ThemeMode.system;
  String storedDestination = 'uyuni';

  bool failToSave = false;

  @override
  Future<ThemeMode> readThemeMode() async {
    return storedMode;
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    if (failToSave) {
      throw StateError('Storage unavailable');
    }

    storedMode = mode;
  }

  @override
  Future<String> readDefaultDestination() async {
    return storedDestination;
  }

  @override
  Future<void> saveDefaultDestination(String regionName) async {
    if (failToSave) {
      throw StateError('Storage unavailable');
    }

    storedDestination = regionName;
  }
}

void main() {
  group('ThemeSettingsNotifier', () {
    test('defaults to System theme', () async {
      final repository = FakeThemeSettingsRepository();

      final notifier = ThemeSettingsNotifier(repository);

      await notifier.load();

      expect(notifier.themeMode, ThemeMode.system);
      expect(notifier.defaultDestination, 'uyuni');

      notifier.dispose();
    });

    test('saves Dark theme', () async {
      final repository = FakeThemeSettingsRepository();

      final notifier = ThemeSettingsNotifier(repository);

      await notifier.load();

      final result = await notifier.setThemeMode(ThemeMode.dark);

      expect(result, isTrue);
      expect(notifier.themeMode, ThemeMode.dark);
      expect(repository.storedMode, ThemeMode.dark);

      notifier.dispose();
    });

    test('restores previously saved theme', () async {
      final repository = FakeThemeSettingsRepository();

      repository.storedMode = ThemeMode.light;

      final notifier = ThemeSettingsNotifier(repository);

      await notifier.load();

      expect(notifier.themeMode, ThemeMode.light);

      notifier.dispose();
    });

    test('handles theme storage errors', () async {
      final repository = FakeThemeSettingsRepository();

      repository.failToSave = true;

      final notifier = ThemeSettingsNotifier(repository);

      await notifier.load();

      final result = await notifier.setThemeMode(ThemeMode.dark);

      expect(result, isFalse);
      expect(notifier.themeMode, ThemeMode.system);
      expect(notifier.error, isNotNull);

      notifier.dispose();
    });

    test('saves default destination', () async {
      final repository = FakeThemeSettingsRepository();

      final notifier = ThemeSettingsNotifier(repository);

      await notifier.load();

      final result = await notifier.setDefaultDestination('kyoto');

      expect(result, isTrue);
      expect(notifier.defaultDestination, 'kyoto');
      expect(repository.storedDestination, 'kyoto');

      notifier.dispose();
    });

    test('restores default destination', () async {
      final repository = FakeThemeSettingsRepository();

      repository.storedDestination = 'almaty';

      final notifier = ThemeSettingsNotifier(repository);

      await notifier.load();

      expect(notifier.defaultDestination, 'almaty');

      notifier.dispose();
    });

    test('handles destination save failure', () async {
      final repository = FakeThemeSettingsRepository();

      final notifier = ThemeSettingsNotifier(repository);

      await notifier.load();

      repository.failToSave = true;

      final result = await notifier.setDefaultDestination('paris');

      expect(result, isFalse);
      expect(notifier.defaultDestination, 'uyuni');
      expect(notifier.error, isNotNull);

      notifier.dispose();
    });
  });
}
