import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// 本地存储 - 用于普通数据持久化
class LocalStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _instance {
    if (_prefs == null) {
      throw StateError('LocalStorage not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // String
  static Future<bool> setString(String key, String value) =>
      _instance.setString(key, value);
  static String? getString(String key) => _instance.getString(key);

  // Int
  static Future<bool> setInt(String key, int value) =>
      _instance.setInt(key, value);
  static int? getInt(String key) => _instance.getInt(key);

  // Bool
  static Future<bool> setBool(String key, bool value) =>
      _instance.setBool(key, value);
  static bool? getBool(String key) => _instance.getBool(key);

  // JSON Object
  static Future<bool> setJson(String key, Map<String, dynamic> value) =>
      _instance.setString(key, jsonEncode(value));

  static Map<String, dynamic>? getJson(String key) {
    final str = _instance.getString(key);
    if (str == null) return null;
    return jsonDecode(str) as Map<String, dynamic>;
  }

  // Remove
  static Future<bool> remove(String key) => _instance.remove(key);

  // Clear all
  static Future<bool> clear() => _instance.clear();
}
