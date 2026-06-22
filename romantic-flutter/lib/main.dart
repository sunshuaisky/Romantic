import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'router/app_router.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/couple_provider.dart';
import 'providers/points_provider.dart';
import 'core/network/api_client.dart';
import 'core/config/app_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();

  ApiClient.init(
    baseUrl: AppConfig.apiBaseUrl,
    onTokenExpired: () async {
      await container.read(authProvider.notifier).logout();
      container.read(userProvider.notifier).clear();
      container.read(coupleProvider.notifier).clear();
      container.read(pointsProvider.notifier).clear();
    },
  );

  runApp(
    UncontrolledProviderScope(container: container, child: const RomanticApp()),
  );
}

class RomanticApp extends ConsumerStatefulWidget {
  const RomanticApp({super.key});

  @override
  ConsumerState<RomanticApp> createState() => _RomanticAppState();
}

class _RomanticAppState extends ConsumerState<RomanticApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initApp();
    });
  }

  Future<void> _initApp() async {
    // 初始化认证状态
    await ref.read(authProvider.notifier).init();
    // 如果已登录，加载用户和情侣信息
    final auth = ref.read(authProvider);
    if (auth.isLoggedIn) {
      try {
        await ref.read(userProvider.notifier).fetchUserInfo();
        await ref.read(coupleProvider.notifier).fetchCoupleInfo();
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Romantic',
      theme: AppTheme.light,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
