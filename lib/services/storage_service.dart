import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class StorageService {
  static final StorageService instance = StorageService._init();
  SharedPreferences? _prefs;

  StorageService._init();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveUser(User user) async {
    await init();
    await _prefs!.setString('user_name', user.name);
    await _prefs!.setString('user_region', user.region);
    await _prefs!.setString('user_cropType', user.cropType);
    await _prefs!.setString('user_language', user.language);
    await _prefs!.setBool('user_isDarkMode', user.isDarkMode);
  }

  Future<User?> getUser() async {
    await init();
    final name = _prefs!.getString('user_name');
    if (name == null) return null;

    return User(
      name: name,
      region: _prefs!.getString('user_region') ?? '',
      cropType: _prefs!.getString('user_cropType') ?? '',
      language: _prefs!.getString('user_language') ?? 'fr',
      isDarkMode: _prefs!.getBool('user_isDarkMode') ?? false,
    );
  }

  Future<void> setLanguage(String language) async {
    await init();
    await _prefs!.setString('user_language', language);
  }

  Future<String> getLanguage() async {
    await init();
    return _prefs!.getString('user_language') ?? 'fr';
  }

  Future<void> setDarkMode(bool isDark) async {
    await init();
    await _prefs!.setBool('user_isDarkMode', isDark);
  }

  Future<bool> getDarkMode() async {
    await init();
    return _prefs!.getBool('user_isDarkMode') ?? false;
  }

  Future<void> clearAll() async {
    await init();
    await _prefs!.clear();
  }
}

