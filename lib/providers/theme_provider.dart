/// # Theme Provider
/// 
/// Manages the application's theme state (light/dark mode).
/// Uses Provider package for reactive state management.
/// 
/// **Responsibilities:**
/// - Toggle between light and dark themes
/// - Notify all listeners when theme changes
/// - Persist theme preference (can be enhanced with SharedPreferences)
/// 
/// **Usage:**
/// - Accessed from Profile page to toggle dark mode
/// - Watched by SpendSnapApp to rebuild with new theme
/// - Controls all UI colors and styling

import 'package:flutter/material.dart';

/// Manages dark/light mode theme state for the entire application.
class ThemeProvider extends ChangeNotifier {
  bool isDark = false;

  void toggleTheme() {
    isDark = !isDark;
    notifyListeners();
  }
}