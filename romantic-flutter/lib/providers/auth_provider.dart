import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth.dart';
import '../services/auth_service.dart';
import '../core/storage/secure_storage.dart';

/// 认证状态
class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final bool isInitialized;
  final String? token;
  final String? error;

  const AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.isInitialized = false,
    this.token,
    this.error,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    bool? isInitialized,
    String? token,
    String? error,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      token: token ?? this.token,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService = AuthService();

  AuthNotifier() : super(const AuthState());

  /// 初始化: 检查已有 Token
  Future<void> init() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final token = await SecureStorage.getToken();
      final expired = await SecureStorage.isTokenExpired();
      if (token != null && !expired) {
        state = state.copyWith(isLoggedIn: true, token: token);
      } else {
        await SecureStorage.clearAuth();
        state = const AuthState(isInitialized: true);
        return;
      }
    } finally {
      state = state.copyWith(isLoading: false, isInitialized: true);
    }
  }

  /// 手机号登录
  Future<LoginResult> phoneLogin({
    required String phone,
    required String code,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _authService.phoneLogin(phone: phone, code: code);
      await _saveToken(result.token);
      state = state.copyWith(
        isLoggedIn: true,
        token: result.token,
        isLoading: false,
      );
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// 登出
  Future<void> logout() async {
    await SecureStorage.clearAuth();
    state = const AuthState(isInitialized: true);
  }

  Future<void> _saveToken(String token) async {
    await SecureStorage.saveToken(token);
    // JWT 默认7天过期
    final expireTime =
        DateTime.now().millisecondsSinceEpoch + 7 * 24 * 3600 * 1000;
    await SecureStorage.saveTokenExpireTime(expireTime);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
