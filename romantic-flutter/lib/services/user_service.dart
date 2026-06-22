import 'dart:io';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/user.dart';

class UserService {
  final ApiClient _client = ApiClient.instance;

  /// 获取个人资料
  Future<User> getProfile() async {
    return _client.get<User>(
      '/user/profile',
      fromJson: (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 更新个人资料
  Future<User> updateProfile(UpdateUserParams params) async {
    return _client.put<User>(
      '/user/profile',
      data: params.toJson(),
      fromJson: (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 上传头像
  Future<String> uploadAvatar(File file) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });
    final result = await _client.post<Map<String, dynamic>>(
      '/user/avatar',
      data: formData,
      fromJson: (json) => json as Map<String, dynamic>,
    );
    return result['avatar'] as String;
  }
}
