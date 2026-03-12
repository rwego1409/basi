import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> _init() async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  static Future<bool?> getBool(String key) async {
    final p = await _init();
    return p.getBool(key);
  }

  static Future<void> setBool(String key, bool value) async {
    final p = await _init();
    await p.setBool(key, value);
  }

  static Future<String?> getString(String key) async {
    final p = await _init();
    return p.getString(key);
  }

  static Future<void> setString(String key, String value) async {
    final p = await _init();
    await p.setString(key, value);
  }
}
