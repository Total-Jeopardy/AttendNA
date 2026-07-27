import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/core/storage/settings_keys.dart';

/// Global app theme mode, persisted in Hive.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => _read();

  ThemeMode _read() {
    final box = Hive.box(AppBoxes.settings);
    final raw = box.get(SettingsKeys.themeMode) as String?;
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final box = Hive.box(AppBoxes.settings);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await box.put(SettingsKeys.themeMode, value);
  }

  void reloadFromStorage() {
    state = _read();
  }
}
