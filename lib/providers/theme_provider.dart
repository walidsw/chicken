import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_themes.dart';

/// Provider that manages the active disguise theme.
/// Persists theme selection using SharedPreferences.
class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'selected_theme_id';

  AppDisguiseTheme _currentTheme = AppThemes.jungleChase;

  AppDisguiseTheme get currentTheme => _currentTheme;

  /// Load the saved theme from SharedPreferences
  Future<void> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_themeKey);
    if (savedId != null) {
      final found = AppThemes.all.where((t) => t.id == savedId);
      if (found.isNotEmpty) {
        _currentTheme = found.first;
        notifyListeners();
      }
    }
  }

  /// Set a new theme and persist the selection
  Future<void> setTheme(AppDisguiseTheme theme) async {
    _currentTheme = theme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, theme.id);
  }
}
