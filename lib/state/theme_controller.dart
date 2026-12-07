import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  bool darkModeEnabled = false;
  bool get isDark => darkModeEnabled;

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    darkModeEnabled = prefs.getBool('is_dark') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    darkModeEnabled = !darkModeEnabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark', darkModeEnabled);
  }
}
