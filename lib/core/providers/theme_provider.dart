import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  // Default to system theme, which will be loaded and potentially overridden.
  ThemeModeNotifier() : super(ThemeMode.system) {
    _loadThemeMode();
  }

  static const String _themeModeKey = 'theme_mode';

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    // Read the stored value as an integer index.
    final themeIndex = prefs.getInt(_themeModeKey);

    if (themeIndex != null && themeIndex < ThemeMode.values.length) {
      // If a valid index is stored, use it.
      state = ThemeMode.values[themeIndex];
    } else {
      // Otherwise, the default remains ThemeMode.system.
      // No need to do anything here.
    }
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    if (state == themeMode) return; // Avoid unnecessary updates
    state = themeMode;
    final prefs = await SharedPreferences.getInstance();
    // Save the theme mode by its index for robustness.
    await prefs.setInt(_themeModeKey, themeMode.index);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);
