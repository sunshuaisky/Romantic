/// API 统一异常
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final dynamic data;

  ApiException({this.statusCode, required this.message, this.data});

  @override
  String toString() => 'ApiException($statusCode): $message';

  /// 业务异常 (后端 BusinessException)
  bool get isBusinessError =>
      statusCode != null && statusCode! >= 400 && statusCode! < 500;

  /// 网络异常
  bool get isNetworkError => statusCode == null;

  /// 未授权
  bool get isUnauthorized => statusCode == 401;
}
