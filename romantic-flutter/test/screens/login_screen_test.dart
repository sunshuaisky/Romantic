import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:romantic_app/core/network/api_client.dart';
import 'package:romantic_app/models/auth.dart';
import 'package:romantic_app/models/couple.dart';
import 'package:romantic_app/models/user.dart';
import 'package:romantic_app/providers/auth_provider.dart';
import 'package:romantic_app/providers/couple_provider.dart';
import 'package:romantic_app/providers/user_provider.dart';
import 'package:romantic_app/screens/login/login_screen.dart';
import 'package:romantic_app/theme/app_colors.dart';
import 'package:romantic_app/theme/app_theme.dart';

class _PendingAuthNotifier extends AuthNotifier {
  final loginCompleter = Completer<LoginResult>();
  int calls = 0;

  @override
  Future<LoginResult> phoneLogin({
    required String phone,
    required String code,
  }) {
    calls++;
    return loginCompleter.future;
  }
}

class _TestUserNotifier extends UserNotifier {
  int calls = 0;

  @override
  Future<User> fetchUserInfo() async {
    calls++;
    return const User(id: 'user');
  }
}

class _LoginCoupleNotifier extends CoupleNotifier {
  int calls = 0;

  @override
  Future<CoupleInfo?> fetchCoupleInfo() async {
    calls++;
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ApiClient.init(baseUrl: 'http://localhost'));

  Future<void> pumpLogin(
    WidgetTester tester, {
    TextScaler textScaler = TextScaler.noScaling,
    List<Override> overrides = const [],
    bool disableAnimations = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const LoginScreen(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: textScaler,
              disableAnimations: disableAnimations,
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('matches the login preview hierarchy and copy', (tester) async {
    await pumpLogin(tester);

    expect(find.byKey(const ValueKey('login-glow-heart')), findsOneWidget);
    expect(find.text('情侣专属空间'), findsOneWidget);
    expect(find.text('登录后开启你们的甜蜜之旅'), findsOneWidget);
    expect(find.text('请输入手机号'), findsOneWidget);
    expect(find.text('请输入验证码'), findsOneWidget);
    expect(find.text('获取验证码'), findsOneWidget);
    expect(find.text('登录'), findsOneWidget);
    expect(find.text('登录即代表同意服务协议与隐私政策'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-phone-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-code-card')), findsOneWidget);
    expect(find.text('手机号'), findsNothing);
    expect(find.text('验证码'), findsNothing);
  });

  testWidgets('matches preview field and button visual contract', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpLogin(tester);

    for (final key in const ['login-phone-frame', 'login-code-frame']) {
      final finder = find.byKey(ValueKey(key));
      expect(tester.getSize(finder), const Size(362, 62));
      final frame = tester.widget<Container>(finder);
      final decoration = frame.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.card);
      expect(decoration.borderRadius, BorderRadius.circular(18));
      expect(decoration.border, Border.all(color: AppColors.line));
      expect(decoration.boxShadow, AppColors.softShadowMd);
    }

    for (final pair in const [
      ('login-phone-frame', '请输入手机号'),
      ('login-code-frame', '请输入验证码'),
    ]) {
      final frameCenterY = tester.getCenter(find.byKey(ValueKey(pair.$1))).dy;
      final hintCenterY = tester.getCenter(find.text(pair.$2)).dy;
      expect((hintCenterY - frameCenterY).abs(), lessThanOrEqualTo(1));
    }

    final submit = find.byKey(const ValueKey('login-submit'));
    expect(tester.getSize(submit), const Size(362, 48));
    final submitBox = tester.widget<DecoratedBox>(
      find.descendant(of: submit, matching: find.byType(DecoratedBox)).first,
    );
    final submitDecoration = submitBox.decoration as BoxDecoration;
    expect(submitDecoration.gradient, AppColors.primaryGradient);
    expect(submitDecoration.borderRadius, BorderRadius.circular(24));
    expect(
      find.descendant(
        of: submit,
        matching: find.byIcon(Icons.favorite_rounded),
      ),
      findsNothing,
    );
  });

  testWidgets('limits phone and verification code input', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(
      find.byKey(const ValueKey('login-phone-field')),
      '138001380001234',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-code-field')),
      '123456789',
    );

    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('login-phone-field')))
          .controller!
          .text,
      '13800138000',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('login-code-field')))
          .controller!
          .text,
      '123456',
    );
  });

  testWidgets('preserves validation messages', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('登录'));
    await tester.pump();
    expect(find.text('请输入手机号'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey('login-phone-field')),
      '13800138000',
    );
    await tester.tap(find.text('登录'));
    await tester.pump();
    expect(find.text('请输入验证码'), findsWidgets);
  });

  testWidgets('preserves the get-code development message', (tester) async {
    await pumpLogin(tester);
    await tester.tap(find.text('获取验证码'));
    await tester.pump();
    expect(find.text('验证码已发送（开发模式：任意6位数字）'), findsOneWidget);
  });

  testWidgets('shows loading and disables submit while logging in', (
    tester,
  ) async {
    final notifier = _PendingAuthNotifier();
    await pumpLogin(
      tester,
      overrides: [authProvider.overrideWith((ref) => notifier)],
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-phone-field')),
      '13800138000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-code-field')),
      '123456',
    );

    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pump();

    expect(find.byKey(const ValueKey('romantic-button-loading')), findsOne);
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pump();
    expect(notifier.calls, 1);
  });

  testWidgets('successful login can finish after screen unmounts', (
    tester,
  ) async {
    final auth = _PendingAuthNotifier();
    final user = _TestUserNotifier();
    final couple = _LoginCoupleNotifier();
    await pumpLogin(
      tester,
      overrides: [
        authProvider.overrideWith((ref) => auth),
        userProvider.overrideWith((ref) => user),
        coupleProvider.overrideWith((ref) => couple),
      ],
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-phone-field')),
      '13800138000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-code-field')),
      '123456',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pump();

    await tester.pumpWidget(const SizedBox());
    auth.loginCompleter.complete(
      const LoginResult(
        token: 'token',
        user: User(id: 'user'),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(user.calls, 1);
    expect(couple.calls, 1);
  });

  testWidgets('stops pulse animation when reduced motion is requested', (
    tester,
  ) async {
    await pumpLogin(tester, disableAnimations: true);
    await tester.pump(const Duration(seconds: 2));

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('renders on a narrow text-scaled phone without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpLogin(tester, textScaler: const TextScaler.linear(2));
    await tester.drag(
      find.byKey(const ValueKey('app-page-scroll-view')),
      const Offset(0, -400),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('登录即代表同意服务协议与隐私政策'), findsOneWidget);
  });

  testWidgets('handles keyboard inset without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await pumpLogin(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('login-code-field')));
    await tester.tap(find.byKey(const ValueKey('login-code-field')));
    await tester.pump();
    final codeField = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('login-code-field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(codeField.focusNode.hasFocus, isTrue);

    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('login-submit')).hitTestable(),
      findsOneWidget,
    );
  });
}
