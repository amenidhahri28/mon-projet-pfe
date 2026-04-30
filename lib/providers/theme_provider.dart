import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class ThemeProvider with ChangeNotifier {
  final StorageService _storageService = StorageService.instance;
  bool _isDarkMode = false;
  String _language = 'fr';

  bool get isDarkMode => _isDarkMode;
  String get language => _language;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _isDarkMode = await _storageService.getDarkMode();
    _language = await _storageService.getLanguage();
    notifyListeners();
  }

  Future<void> setDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    await _storageService.setDarkMode(isDark);
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    _language = language;
    await _storageService.setLanguage(language);
    notifyListeners();
  }
}