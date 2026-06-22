import 'package:dio/dio.dart';
import '../config/app_config.dart';
import 'auth_interceptor.dart';
import 'api_exception.dart';

/// API 客户端 - Dio 封装
class ApiClient {
  static ApiClient? _instance;
  late final Dio _dio;

  ApiClient._({
    required String baseUrl,
    Future<void> Function()? onTokenExpired,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(AuthInterceptor(onTokenExpired: onTokenExpired));
    if (AppConfig.enableNetworkLogging) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true, error: true),
      );
    }
  }

  /// 初始化单例
  static void init({
    required String baseUrl,
    Future<void> Function()? onTokenExpired,
  }) {
    _instance = ApiClient._(baseUrl: baseUrl, onTokenExpired: onTokenExpired);
  }

  /// 获取单例
  static ApiClient get instance {
    if (_instance == null) {
      throw StateError('ApiClient not initialized. Call init() first.');
    }
    return _instance!;
  }

  /// GET
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
    bool noAuth = false,
  }) async {
    final response = await _request(
      () => _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(extra: {'noAuth': noAuth}),
      ),
    );
    return fromJson != null ? fromJson(response) : response as T;
  }

  /// POST
  Future<T> post<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
    bool noAuth = false,
  }) async {
    final response = await _request(
      () => _dio.post(
        path,
        data: data,
        options: Options(extra: {'noAuth': noAuth}),
      ),
    );
    return fromJson != null ? fromJson(response) : response as T;
  }

  /// PUT
  Future<T> put<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
    bool noAuth = false,
  }) async {
    final response = await _request(
      () => _dio.put(
        path,
        data: data,
        options: Options(extra: {'noAuth': noAuth}),
      ),
    );
    return fromJson != null ? fromJson(response) : response as T;
  }

  /// PATCH
  Future<T> patch<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
    bool noAuth = false,
  }) async {
    final response = await _request(
      () => _dio.patch(
        path,
        data: data,
        options: Options(extra: {'noAuth': noAuth}),
      ),
    );
    return fromJson != null ? fromJson(response) : response as T;
  }

  /// DELETE
  Future<T> delete<T>(
    String path, {
    T Function(dynamic)? fromJson,
    bool noAuth = false,
  }) async {
    final response = await _request(
      () => _dio.delete(path, options: Options(extra: {'noAuth': noAuth})),
    );
    return fromJson != null ? fromJson(response) : response as T;
  }

  /// 统一请求处理
  Future<dynamic> _request(Future<Response> Function() request) async {
    try {
      final response = await request();
      // NestJS 默认返回 { code, data, message } 格式
      final body = response.data;
      if (body is Map && body.containsKey('data')) {
        // 检查业务错误码（code 非 0 和 200 均视为业务异常）
        final code = body['code'];
        if (code != null && code != 0 && code != 200) {
          throw ApiException(
            statusCode: code is int ? code : int.tryParse(code.toString()),
            message: body['message']?.toString() ?? '请求失败',
            data: body['data'],
          );
        }
        return body['data'];
      }
      return body;
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  ApiException _handleDioError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      String message = '请求失败';
      if (data is Map) {
        message = data['message']?.toString() ?? message;
      }
      return ApiException(
        statusCode: e.response!.statusCode,
        message: message,
        data: data,
      );
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(message: '网络连接超时');
      case DioExceptionType.connectionError:
        return ApiException(message: '网络连接失败');
      default:
        return ApiException(message: e.message ?? '未知网络错误');
    }
  }
}
