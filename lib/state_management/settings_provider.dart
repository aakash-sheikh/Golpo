import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _notificationsKey = 'notifications_enabled';
  static const String _darkModeKey = 'dark_mode_enabled';

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkModeEnabled => _darkModeEnabled;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    _notificationsEnabled =
        prefs.getBool(_notificationsKey) ?? true;

    _darkModeEnabled =
        prefs.getBool(_darkModeKey) ?? false;

    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notificationsEnabled = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      _notificationsKey,
      value,
    );

    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkModeEnabled = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      _darkModeKey,
      value,
    );

    notifyListeners();
  }
}