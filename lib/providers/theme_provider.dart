import 'package:flutter/material.dart';

import '../services/settings_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider({SettingsService? settingsService})
    : _settings = settingsService ?? SettingsService() {
    _load();
  }

  final SettingsService _settings;
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> _load() async {
    _isDarkMode = await _settings.isDarkMode();
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await _settings.setDarkMode(_isDarkMode);
  }
}
