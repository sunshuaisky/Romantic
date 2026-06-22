import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';

/// JWT Token 拦截器 - 自动附加 Authorization header
class AuthInterceptor extends Interceptor {
  /// 登出回调 (Token 过期时调用)
  final Future<void> Function()? onTokenExpired;

  AuthInterceptor({this.onTokenExpired});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // 跳过不需要认证的接口
    final noAuth = options.extra['noAuth'] == true;
    if (!noAuth) {
      final token = await SecureStorage.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token 过期，触发登出
      await SecureStorage.clearAuth();
      await onTokenExpired?.call();
    }
    handler.next(err);
  }
}
