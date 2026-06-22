import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/task/task_screen.dart';
import '../screens/task/task_create_screen.dart';
import '../screens/task/task_detail_screen.dart';
import '../screens/gift/gift_screen.dart';
import '../screens/gift/gift_create_screen.dart';
import '../screens/gift/exchanges_screen.dart';
import '../screens/gift/gift_detail_screen.dart';
import '../screens/me/me_screen.dart';
import '../screens/about/about_screen.dart';
import '../screens/couple/bind_screen.dart';
import 'shell_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isInitialized = authState.isInitialized;
      final isLoggedIn = authState.isLoggedIn;
      final isSplashRoute = state.matchedLocation == '/splash';
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isInitialized) return isSplashRoute ? null : '/splash';
      if (isSplashRoute) return isLoggedIn ? '/' : '/login';
      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(
            path: '/task',
            builder: (context, state) => const TaskScreen(),
          ),
          GoRoute(
            path: '/gift',
            builder: (context, state) => const GiftScreen(),
          ),
          GoRoute(path: '/me', builder: (context, state) => const MeScreen()),
        ],
      ),
      GoRoute(
        path: '/task/create',
        builder: (context, state) => const TaskCreateScreen(),
      ),
      GoRoute(
        path: '/task/:id',
        builder: (context, state) =>
            TaskDetailScreen(taskId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/gift/create',
        builder: (context, state) => const GiftCreateScreen(),
      ),
      GoRoute(
        path: '/gift/exchanges',
        builder: (context, state) => const ExchangesScreen(),
      ),
      GoRoute(
        path: '/gift/:id',
        builder: (context, state) =>
            GiftDetailScreen(giftId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/me/about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/couple/bind',
        builder: (context, state) => const BindScreen(),
      ),
    ],
  );
});
