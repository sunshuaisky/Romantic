import '../core/network/api_client.dart';
import '../models/auth.dart';

class AuthService {
  final ApiClient _client = ApiClient.instance;

  /// 手机号登录 (新)
  Future<LoginResult> phoneLogin({
    required String phone,
    required String code,
  }) async {
    return _client.post<LoginResult>(
      '/auth/phone-login',
      data: {'phone': phone, 'code': code},
      fromJson: (json) => LoginResult.fromJson(json as Map<String, dynamic>),
      noAuth: true,
    );
  }

  /// 微信登录 (保留给小程序)
  Future<LoginResult> wxLogin({
    required String code,
    String? nickname,
    String? avatar,
  }) async {
    return _client.post<LoginResult>(
      '/auth/wx-login',
      data: {'code': code, 'nickname': ?nickname, 'avatar': ?avatar},
      fromJson: (json) => LoginResult.fromJson(json as Map<String, dynamic>),
      noAuth: true,
    );
  }
}
