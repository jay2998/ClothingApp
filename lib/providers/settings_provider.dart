import 'package:flutter/material.dart';

import '../core/services/storage_service.dart';

/// Holds the shopper's display preferences.
///
/// Today that is just the theme. The choice is persisted, so it survives a
/// restart, and defaults to [ThemeMode.system] until the shopper picks a side.
class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  /// True only when the shopper has explicitly chosen the dark theme.
  bool get isDark => _themeMode == ThemeMode.dark;

  /// Reads the saved preference. Safe to call before the first frame; a missing
  /// value simply leaves the default system theme in place.
  void load() {
    final name = StorageService.getThemeModeName();
    _themeMode = switch (name) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  /// Turns the dark theme on or off and remembers the choice. Choosing light
  /// (rather than system) keeps the switch's meaning unambiguous once toggled.
  Future<void> setDarkMode(bool enabled) async {
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await StorageService.setThemeModeName(mode.name);
  }
}
