import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _notificationsKey =
      'notifications_enabled';

  static const String _darkModeKey =
      'dark_mode_enabled';

  static const String _activeStatusKey =
      'active_status_enabled';

  static const String _languageKey =
      'language';

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _activeStatusEnabled = true;

  String _language = 'English';

  // ============================================================
  // GETTERS
  // ============================================================

  bool get notificationsEnabled =>
      _notificationsEnabled;

  bool get darkModeEnabled =>
      _darkModeEnabled;

  bool get activeStatusEnabled =>
      _activeStatusEnabled;

  String get language => _language;

  // ============================================================
  // LOAD SETTINGS
  // ============================================================

  Future<void> loadSettings() async {
    final prefs =
        await SharedPreferences.getInstance();

    _notificationsEnabled =
        prefs.getBool(_notificationsKey) ?? true;

    _darkModeEnabled =
        prefs.getBool(_darkModeKey) ?? false;

    _activeStatusEnabled =
        prefs.getBool(_activeStatusKey) ?? true;

    _language =
        prefs.getString(_languageKey) ?? 'English';

    notifyListeners();
  }

  // ============================================================
  // NOTIFICATIONS
  // ============================================================

  Future<void> setNotifications(
      bool value) async {
    _notificationsEnabled = value;

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(
      _notificationsKey,
      value,
    );

    notifyListeners();
  }

  // ============================================================
  // DARK MODE
  // ============================================================

  Future<void> setDarkMode(
      bool value) async {
    _darkModeEnabled = value;

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(
      _darkModeKey,
      value,
    );

    notifyListeners();
  }

  // ============================================================
  // ACTIVE STATUS
  // ============================================================

  Future<void> setActiveStatus(
      bool value) async {
    _activeStatusEnabled = value;

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(
      _activeStatusKey,
      value,
    );

    notifyListeners();
  }

  // ============================================================
  // LANGUAGE
  // ============================================================

  Future<void> setLanguage(
      String value) async {
    _language = value;

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      _languageKey,
      value,
    );

    notifyListeners();
  }
}