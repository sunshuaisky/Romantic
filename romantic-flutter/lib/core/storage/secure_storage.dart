import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 安全存储 - 用于 Token 持久化
class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyToken = 'auth_token';
  static const _keyTokenExpire = 'token_expire_time';

  /// 保存 Token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  /// 读取 Token
  static Future<String?> getToken() async {
    return _storage.read(key: _keyToken);
  }

  /// 保存 Token 过期时间 (毫秒时间戳)
  static Future<void> saveTokenExpireTime(int expireTime) async {
    await _storage.write(key: _keyTokenExpire, value: expireTime.toString());
  }

  /// 读取 Token 过期时间
  static Future<int?> getTokenExpireTime() async {
    final val = await _storage.read(key: _keyTokenExpire);
    return val != null ? int.tryParse(val) : null;
  }

  /// Token 是否过期
  static Future<bool> isTokenExpired() async {
    final expireTime = await getTokenExpireTime();
    if (expireTime == null) return true;
    return DateTime.now().millisecondsSinceEpoch >= expireTime;
  }

  /// 清除所有认证数据
  static Future<void> clearAuth() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyTokenExpire);
  }

  /// 清除所有数据
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
