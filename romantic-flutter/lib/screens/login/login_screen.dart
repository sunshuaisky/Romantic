import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/couple_provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isSubmitting = false;

  late final AnimationController _pulseController;
  late final AnimationController _fadeController;
  late final Animation<double> _pulseAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulseController.stop();
    } else if (!_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final phone = _phoneController.text.trim();
    final code = _codeController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请输入手机号')));
      return;
    }
    if (code.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请输入验证码')));
      return;
    }

    final authNotifier = ref.read(authProvider.notifier);
    final userNotifier = ref.read(userProvider.notifier);
    final coupleNotifier = ref.read(coupleProvider.notifier);
    setState(() => _isSubmitting = true);
    try {
      await authNotifier.phoneLogin(phone: phone, code: code);
      await userNotifier.fetchUserInfo();
      await coupleNotifier.fetchCoupleInfo();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('登录成功')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('登录失败: $error')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _sendCode() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('验证码已发送（开发模式：任意6位数字）')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPage(
      padding: const EdgeInsets.fromLTRB(34, 28, 34, 28),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            const SizedBox(height: 14),
            _GlowHeart(controller: _pulseController, animation: _pulseAnimation),
            const SizedBox(height: 26),
            Text(
              '情侣专属空间',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '登录后开启你们的甜蜜之旅',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 30),
            _LoginFieldFrame(
              key: const ValueKey('login-phone-card'),
              frameKey: const ValueKey('login-phone-frame'),
              icon: Icons.phone_iphone_rounded,
              child: TextField(
                key: const ValueKey('login-phone-field'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                maxLines: 1,
                textAlignVertical: TextAlignVertical.center,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                decoration: _fieldDecoration('请输入手机号'),
              ),
            ),
            const SizedBox(height: 16),
            _LoginFieldFrame(
              key: const ValueKey('login-code-card'),
              frameKey: const ValueKey('login-code-frame'),
              icon: Icons.lock_outline_rounded,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('login-code-field'),
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      maxLines: 1,
                      textAlignVertical: TextAlignVertical.center,
                      onSubmitted: (_) => _isSubmitting ? null : _handleLogin(),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: _fieldDecoration('请输入验证码'),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: _isSubmitting ? null : _sendCode,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.strawberryDeep,
                      disabledForegroundColor: AppColors.muted,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      textStyle: const TextStyle(
                        fontFamily: 'PingFang SC',
                        fontFamilyFallback: ['Microsoft YaHei', 'sans-serif'],
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: const Text('获取验证码'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            _LoginSubmitButton(
              key: const ValueKey('login-submit'),
              label: '登录',
              loading: _isSubmitting,
              onPressed: _isSubmitting ? null : _handleLogin,
            ),
            const SizedBox(height: 22),
            Text(
              '登录即代表同意服务协议与隐私政策',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'PingFang SC',
        fontFamilyFallback: ['Microsoft YaHei', 'sans-serif'],
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.muted,
      ),
      filled: false,
      isDense: true,
      constraints: const BoxConstraints(minHeight: 48),
      contentPadding: const EdgeInsets.only(top: 11),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
    );
  }
}

class _LoginFieldFrame extends StatelessWidget {
  final Key? frameKey;
  final IconData icon;
  final Widget child;

  const _LoginFieldFrame({
    super.key,
    this.frameKey,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: frameKey,
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
        boxShadow: AppColors.softShadowMd,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.strawberrySoft,
            ),
            child: Icon(icon, size: 20, color: AppColors.strawberry),
          ),
          const SizedBox(width: 14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _LoginSubmitButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  const _LoginSubmitButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onPressed != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: loading ? '$label，加载中' : label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: enabled ? null : AppColors.cream2,
            gradient: enabled ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                child: Center(
                  child: loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.cream0),
                        )
                      : Text(
                          label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: enabled ? AppColors.cream0 : AppColors.soft,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowHeart extends StatelessWidget {
  final AnimationController controller;
  final Animation<double> animation;

  const _GlowHeart({required this.controller, required this.animation});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.scale(
        scale: reduceMotion ? 1 : animation.value,
        child: child,
      ),
      child: Stack(
        key: const ValueKey('login-glow-heart'),
        alignment: Alignment.center,
        children: [
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.strawberry.withValues(alpha: 0.20),
                  AppColors.peach.withValues(alpha: 0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: AppColors.primaryGlow(0.28),
            ),
            child: Transform.rotate(
              angle: reduceMotion
                  ? 0
                  : math.sin(controller.value * math.pi * 2) * 0.04,
              child: const Icon(Icons.favorite_rounded, size: 42, color: AppColors.cream0),
            ),
          ),
        ],
      ),
    );
  }
}
