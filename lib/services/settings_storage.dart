import 'package:shared_preferences/shared_preferences.dart';

/// Tema tercihini (açık/koyu/sistem) kalıcı olarak saklar.
class SettingsStorage {
  static const _themeKey = 'theme_mode';

  Future<String?> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeKey);
  }

  Future<void> saveThemeMode(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, value);
  }
}
