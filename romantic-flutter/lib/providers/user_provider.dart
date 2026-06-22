import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class UserNotifier extends StateNotifier<User?> {
  final UserService _userService = UserService();

  UserNotifier() : super(null);

  /// 获取用户信息
  Future<User> fetchUserInfo() async {
    final user = await _userService.getProfile();
    state = user;
    return user;
  }

  /// 更新用户信息
  Future<User> updateProfile(UpdateUserParams params) async {
    final user = await _userService.updateProfile(params);
    state = user;
    return user;
  }

  /// 设置用户信息 (登录后直接设置)
  void setUser(User user) {
    state = user;
  }

  /// 清除
  void clear() {
    state = null;
  }
}

final userProvider = StateNotifierProvider<UserNotifier, User?>((ref) {
  return UserNotifier();
});
