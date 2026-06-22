import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:romantic_app/core/network/api_client.dart';
import 'package:romantic_app/core/config/app_config.dart';
import 'package:romantic_app/models/couple.dart';
import 'package:romantic_app/models/points.dart';
import 'package:romantic_app/models/user.dart';
import 'package:romantic_app/providers/auth_provider.dart';
import 'package:romantic_app/providers/couple_provider.dart';
import 'package:romantic_app/providers/points_provider.dart';
import 'package:romantic_app/providers/user_provider.dart';
import 'package:romantic_app/screens/home/home_screen.dart';
import 'package:romantic_app/theme/app_colors.dart';
import 'package:romantic_app/theme/app_theme.dart';
import 'package:romantic_app/widgets/icon_well.dart';
import 'package:romantic_app/widgets/romantic_button.dart';

class _AuthNotifier extends AuthNotifier {
  _AuthNotifier(bool loggedIn) {
    state = AuthState(isLoggedIn: loggedIn, isInitialized: true);
  }
}

class _CoupleNotifier extends CoupleNotifier {
  _CoupleNotifier(CoupleInfo? value) {
    state = value;
  }

  @override
  Future<CoupleInfo?> fetchCoupleInfo() async => state;
}

class _PendingCoupleNotifier extends CoupleNotifier {
  final completer = Completer<CoupleInfo?>();

  _PendingCoupleNotifier() {
    state = couple;
  }

  @override
  Future<CoupleInfo?> fetchCoupleInfo() => completer.future;
}

class _NullPendingCoupleNotifier extends CoupleNotifier {
  final completer = Completer<CoupleInfo?>();

  @override
  Future<CoupleInfo?> fetchCoupleInfo() => completer.future;
}

class _NullErrorCoupleNotifier extends CoupleNotifier {
  @override
  Future<CoupleInfo?> fetchCoupleInfo() => Future.error('fixture load error');
}

class _ErrorCoupleNotifier extends CoupleNotifier {
  _ErrorCoupleNotifier() {
    state = couple;
  }

  @override
  Future<CoupleInfo?> fetchCoupleInfo() => Future.error('fixture load error');
}

class _PointsNotifier extends PointsNotifier {
  _PointsNotifier(PointsBalance value) {
    state = value;
  }

  @override
  Future<PointsBalance> fetchBalance() async => state;
}

class _UserNotifier extends UserNotifier {
  _UserNotifier() {
    state = const User(id: 'user-fixture', nickname: '小满');
  }
}

class _MutableUserNotifier extends UserNotifier {}

class _SerialCoupleNotifier extends CoupleNotifier {
  final gates = <Completer<void>>[];
  int calls = 0;
  int active = 0;
  int maxActive = 0;

  _SerialCoupleNotifier() {
    state = couple;
  }

  @override
  Future<CoupleInfo?> fetchCoupleInfo() async {
    calls++;
    active++;
    maxActive = active > maxActive ? active : maxActive;
    final gate = Completer<void>();
    gates.add(gate);
    await gate.future;
    active--;
    return state;
  }

  void release(int call) => gates[call - 1].complete();
}

class _SerialPointsNotifier extends PointsNotifier {
  final gates = <Completer<void>>[];
  int calls = 0;
  int active = 0;
  int maxActive = 0;

  _SerialPointsNotifier() {
    state = points;
  }

  @override
  Future<PointsBalance> fetchBalance() async {
    calls++;
    active++;
    maxActive = active > maxActive ? active : maxActive;
    final gate = Completer<void>();
    gates.add(gate);
    await gate.future;
    active--;
    return state;
  }

  void release(int call) => gates[call - 1].complete();
}

const couple = CoupleInfo(
  coupleId: 'couple-fixture',
  partnerId: 'partner-fixture',
  anniversary: '2026-06-01',
  boundAt: '2026-06-01T00:00:00.000',
  userNickname: '小满',
  partnerNickname: '阿川',
);
const points = PointsBalance(balance: 731, totalEarned: 900, totalSpent: 169);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fixtureHttp = _FixtureHttpOverrides();
  final previousHttpOverrides = HttpOverrides.current;
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() async {
    HttpOverrides.global = fixtureHttp;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async => null);
  });

  tearDownAll(() {
    HttpOverrides.global = previousHttpOverrides;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  late GoRouter router;

  Future<void> pumpHome(
    WidgetTester tester, {
    CoupleNotifier? coupleNotifier,
    PointsNotifier? pointsNotifier,
    UserNotifier? userNotifier,
    bool loggedIn = false,
    bool resetFixture = true,
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    if (loggedIn) {
      if (resetFixture) fixtureHttp.reset();
      ApiClient.init(baseUrl: 'http://fixture.test');
    } else {
      ApiClient.init(baseUrl: 'http://localhost');
    }
    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        for (final path in const [
          '/couple/bind',
          '/task',
          '/task/task-fixture',
          '/gift',
          '/gift/gift-fixture',
        ])
          GoRoute(
            path: path,
            builder: (context, state) =>
                Scaffold(body: Text(path, key: ValueKey('route-$path'))),
          ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => _AuthNotifier(loggedIn)),
          coupleProvider.overrideWith(
            (ref) => coupleNotifier ?? _CoupleNotifier(couple),
          ),
          pointsProvider.overrideWith(
            (ref) => pointsNotifier ?? _PointsNotifier(points),
          ),
          userProvider.overrideWith((ref) => userNotifier ?? _UserNotifier()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  tearDown(() => router.dispose());

  testWidgets('matches preview summary hierarchy with real provider values', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('今天也要把喜欢说出来'), findsOneWidget);
    expect(find.text('情侣专属空间'), findsOneWidget);
    expect(find.text('已绑定'), findsNothing);
    final daysText = tester.widget<Text>(
      find.byKey(const ValueKey('home-days-value')),
    );
    expect(daysText.data, startsWith('在一起 '));
    expect(daysText.data, endsWith(' 天'));
    expect(find.text('731 积分'), findsNothing);

    expect(find.text('小满'), findsNothing);
    expect(find.text('阿川'), findsNothing);
    expect(find.text('甜蜜余额'), findsNothing);
    expect(find.text('128'), findsNothing);
    expect(find.text('260 积分'), findsNothing);
    expect(find.text('周末甜品券'), findsNothing);
  });

  testWidgets('shows dynamic pending title, category summary, and route', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('0 件待处理'), findsOneWidget);
    expect(find.text('任务确认、礼物定价和兑换请求'), findsOneWidget);
    await tester.tap(find.text('0 件待处理'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('route-/task')), findsOneWidget);
  });

  testWidgets('shows unbound state and navigates to bind', (tester) async {
    await pumpHome(tester, coupleNotifier: _CoupleNotifier(null));

    expect(find.text('还没有绑定另一半'), findsOneWidget);
    expect(find.text('绑定后可一起完成任务赚积分'), findsOneWidget);
    final bindButton = tester.widget<RomanticButton>(
      find.ancestor(
        of: find.text('去绑定'),
        matching: find.byType(RomanticButton),
      ),
    );
    expect(bindButton.variant, RomanticButtonVariant.primary);
    await tester.tap(find.text('去绑定'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('route-/couple/bind')), findsOneWidget);
  });

  testWidgets('shows empty sections without extra all-actions and routes', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('今天还没有小任务'), findsOneWidget);
    expect(find.text('还没有待定价的愿望礼物'), findsOneWidget);
    expect(find.text('全部任务'), findsNothing);
    expect(find.text('全部礼物'), findsNothing);

    await tester.tap(find.text('今天的小任务'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('route-/task')), findsOneWidget);

    router.go('/');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.text('愿望礼物'));
    await tester.tap(find.text('愿望礼物'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('route-/gift')), findsOneWidget);
  });

  testWidgets('loading and error come from actual fetch state', (tester) async {
    final pending = _PendingCoupleNotifier();
    await pumpHome(tester, coupleNotifier: pending, loggedIn: true);

    expect(find.text('正在更新甜蜜日常'), findsOneWidget);
    pending.completer.completeError('fixture load error');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('加载失败'), findsOneWidget);
    expect(find.text('暂时无法加载首页内容，请稍后重试'), findsOneWidget);
  });

  testWidgets('direct fetch error shows retryable error state', (tester) async {
    await pumpHome(
      tester,
      coupleNotifier: _ErrorCoupleNotifier(),
      loggedIn: true,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('加载失败'), findsOneWidget);
    expect(find.text('重新加载'), findsOneWidget);
  });

  testWidgets('null couple shows bind action instead of loading failure', (
    tester,
  ) async {
    final pending = _NullPendingCoupleNotifier();
    await pumpHome(tester, coupleNotifier: pending, loggedIn: true);

    expect(find.text('还没有绑定另一半'), findsOneWidget);
    expect(find.text('去绑定'), findsOneWidget);
    expect(find.text('正在更新甜蜜日常'), findsNothing);
    expect(find.text('加载失败'), findsNothing);

    pending.completer.completeError('fixture load error');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('还没有绑定另一半'), findsOneWidget);
    expect(find.text('加载失败'), findsNothing);

    await pumpHome(
      tester,
      coupleNotifier: _NullErrorCoupleNotifier(),
      loggedIn: true,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('还没有绑定另一半'), findsOneWidget);
    expect(find.text('加载失败'), findsNothing);
  });

  testWidgets(
    'latest overlapping refresh wins and stale request cannot clear it',
    (tester) async {
      fixtureHttp.reset();
      fixtureHttp.holdFirstAssignee = true;
      await pumpHome(tester, loggedIn: true, resetFixture: false);
      await _pumpUntilCount(tester, () => fixtureHttp.assigneeCount, 1);

      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      final latestRefresh = refresh.onRefresh();
      fixtureHttp.releaseFirstAssignee();
      await _pumpUntil(tester, find.text('真实任务标题 2'));
      await latestRefresh;

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('真实任务标题 2'), findsOneWidget);
      expect(find.text('真实任务标题 1'), findsNothing);
      expect(find.text('正在更新甜蜜日常'), findsNothing);
    },
  );

  testWidgets('refetches with current user id when user becomes ready', (
    tester,
  ) async {
    ApiClient.init(baseUrl: 'http://fixture.test');
    final userNotifier = _MutableUserNotifier();
    fixtureHttp.reset();
    fixtureHttp.qualityFixture = true;
    await pumpHome(
      tester,
      loggedIn: true,
      resetFixture: false,
      userNotifier: userNotifier,
    );
    await _pumpUntilCount(tester, () => fixtureHttp.assigneeCount, 1);

    userNotifier.setUser(const User(id: 'user-fixture', nickname: '小满'));
    await _pumpUntil(tester, find.text('21 件待处理'));

    expect(fixtureHttp.assigneeCount, 2);
    expect(find.text('重复任务'), findsOneWidget);
  });

  testWidgets('coalesces refreshes and never overlaps provider mutations', (
    tester,
  ) async {
    ApiClient.init(baseUrl: 'http://fixture.test');
    final coupleNotifier = _SerialCoupleNotifier();
    final pointsNotifier = _SerialPointsNotifier();
    await pumpHome(
      tester,
      loggedIn: true,
      coupleNotifier: coupleNotifier,
      pointsNotifier: pointsNotifier,
    );
    await _pumpUntilCount(tester, () => coupleNotifier.calls, 1);

    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    final firstRefresh = refresh.onRefresh();
    final secondRefresh = refresh.onRefresh();
    await tester.pump();
    expect(coupleNotifier.calls, 1);

    coupleNotifier.release(1);
    await _pumpUntilCount(tester, () => pointsNotifier.calls, 1);
    pointsNotifier.release(1);
    await _pumpUntilCount(tester, () => coupleNotifier.calls, 2);
    coupleNotifier.release(2);
    await _pumpUntilCount(tester, () => pointsNotifier.calls, 2);
    pointsNotifier.release(2);
    await _pumpUntil(tester, find.text('真实任务标题 2'));
    await firstRefresh;
    await secondRefresh;
    await tester.pump();

    expect(coupleNotifier.calls, 2);
    expect(pointsNotifier.calls, 2);
    expect(coupleNotifier.maxActive, 1);
    expect(pointsNotifier.maxActive, 1);
  });

  testWidgets('disposing during fetch causes no lifecycle exception', (
    tester,
  ) async {
    final pending = _PendingCoupleNotifier();
    await pumpHome(tester, coupleNotifier: pending, loggedIn: true);

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    pending.completer.complete(couple);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'deduplicates actionable tasks and uses complete pending totals',
    (tester) async {
      fixtureHttp.reset();
      fixtureHttp.qualityFixture = true;
      await pumpHome(tester, loggedIn: true, resetFixture: false);
      await _pumpUntil(tester, find.text('21 件待处理'));

      expect(find.text('重复任务'), findsOneWidget);
      expect(find.text('拒绝任务'), findsNothing);
      expect(find.text('21 件待处理'), findsOneWidget);
    },
  );

  testWidgets('counts pending items across every API page', (tester) async {
    fixtureHttp.reset();
    fixtureHttp.paginationFixture = true;
    await pumpHome(tester, loggedIn: true, resetFixture: false);
    await _pumpUntil(tester, find.text('第二页任务'));
    final pendingLabels = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .where((text) => text?.endsWith('件待处理') ?? false);

    expect(find.text('第一页任务'), findsOneWidget);
    expect(find.text('第二页任务'), findsOneWidget);
    expect(pendingLabels, contains('10 件待处理'));
    expect(fixtureHttp.requestedSecondPages, greaterThanOrEqualTo(6));
  });

  testWidgets('bounds remaining-page concurrency while keeping full count', (
    tester,
  ) async {
    fixtureHttp.reset();
    fixtureHttp.boundedPaginationFixture = true;
    await pumpHome(tester, loggedIn: true, resetFixture: false);
    await _pumpUntil(tester, find.text('14 件待处理'));

    expect(fixtureHttp.remainingPageRequests, 9);
    expect(fixtureHttp.maxInFlightRemainingPages, greaterThan(1));
    expect(fixtureHttp.maxInFlightRemainingPages, lessThanOrEqualTo(4));
    expect(find.text('14 件待处理'), findsOneWidget);
  });

  testWidgets('relative avatar uses configured API base URL', (tester) async {
    ApiClient.init(baseUrl: 'http://localhost');
    await pumpHome(
      tester,
      coupleNotifier: _CoupleNotifier(
        couple.copyWith(userAvatar: '/uploads/avatar.png'),
      ),
    );

    final image =
        tester
                .widgetList<CircleAvatar>(find.byType(CircleAvatar))
                .first
                .foregroundImage!
            as NetworkImage;
    expect(image.url, '${AppConfig.apiBaseUrl}/uploads/avatar.png');
  });

  testWidgets('interactive section titles have 48px touch targets', (
    tester,
  ) async {
    await pumpHome(tester);

    for (final title in ['今天的小任务', '愿望礼物']) {
      final target = find.ancestor(
        of: find.text(title),
        matching: find.byType(InkWell),
      );
      final size = tester.getSize(target);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('renders real task and gift data with preview card treatments', (
    tester,
  ) async {
    await pumpHome(tester, loggedIn: true);
    await _pumpUntil(tester, find.text('真实愿望礼物'));

    expect(find.text('真实任务标题 1'), findsOneWidget);
    expect(find.text('+23 积分'), findsNothing);
    expect(find.text('真实愿望礼物'), findsOneWidget);

    final taskIcon = tester.widget<IconWell>(
      find.byKey(const ValueKey('home-task-icon-task-fixture')),
    );
    expect(taskIcon.backgroundColor, AppColors.strawberrySoft);
    expect(taskIcon.foregroundColor, AppColors.strawberry);
    final taskPoints = tester.widget<Container>(
      find.byKey(const ValueKey('home-task-points-task-fixture')),
    );
    expect(
      (taskPoints.decoration! as BoxDecoration).color,
      AppColors.honeySoft,
    );
    final giftIcon = tester.widget<IconWell>(
      find.byKey(const ValueKey('home-gift-icon-gift-fixture')),
    );
    expect(giftIcon.backgroundColor, AppColors.skySoft);
    expect(giftIcon.foregroundColor, AppColors.sky);
  });

  testWidgets('real task and gift cards preserve detail routes', (
    tester,
  ) async {
    await pumpHome(tester, loggedIn: true);
    await _pumpUntil(tester, find.text('真实愿望礼物'));

    await tester.tap(find.text('真实任务标题 1'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('route-/task/task-fixture')),
      findsOneWidget,
    );

    router.go('/');
    await _pumpUntil(tester, find.text('真实愿望礼物'));
    await tester.ensureVisible(find.text('真实愿望礼物'));
    await tester.tap(find.text('真实愿望礼物'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('route-/gift/gift-fixture')),
      findsOneWidget,
    );
  });

  testWidgets('pull to refresh triggers the real fetch pipeline', (
    tester,
  ) async {
    await pumpHome(tester, loggedIn: true);
    await _pumpUntil(tester, find.text('真实愿望礼物'));
    expect(find.text('真实任务标题 1'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('app-page-scroll-view')),
      const Offset(0, 500),
    );
    await _pumpUntil(tester, find.text('真实任务标题 2'));
  });

  testWidgets('renders narrow phone with scaled text without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpHome(tester, textScaler: const TextScaler.linear(2));

    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 250)),
  );
  for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsOneWidget);
}

Future<void> _pumpUntilCount(
  WidgetTester tester,
  int Function() value,
  int expected,
) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  for (var i = 0; i < 80 && value() < expected; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(value(), greaterThanOrEqualTo(expected));
}

class _FixtureHttpOverrides extends HttpOverrides {
  int assigneeCount = 0;
  bool holdFirstAssignee = false;
  bool qualityFixture = false;
  bool paginationFixture = false;
  bool boundedPaginationFixture = false;
  int requestedSecondPages = 0;
  int remainingPageRequests = 0;
  int inFlightRemainingPages = 0;
  int maxInFlightRemainingPages = 0;
  Completer<void>? _firstAssigneeGate;

  void reset() {
    assigneeCount = 0;
    holdFirstAssignee = false;
    qualityFixture = false;
    paginationFixture = false;
    boundedPaginationFixture = false;
    requestedSecondPages = 0;
    remainingPageRequests = 0;
    inFlightRemainingPages = 0;
    maxInFlightRemainingPages = 0;
    _firstAssigneeGate = null;
  }

  void releaseFirstAssignee() => _firstAssigneeGate?.complete();

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _FixtureHttpClient(this);

  Future<List<int>> responseFor(Uri uri) async {
    if (uri.path == '/uploads/avatar.png') {
      return base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
    }
    dynamic data = _page(const []);
    final page = int.tryParse(uri.queryParameters['page'] ?? '') ?? 1;
    if (page == 2) requestedSecondPages++;
    if (boundedPaginationFixture) {
      if (page > 1) {
        remainingPageRequests++;
        inFlightRemainingPages++;
        if (inFlightRemainingPages > maxInFlightRemainingPages) {
          maxInFlightRemainingPages = inFlightRemainingPages;
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
        inFlightRemainingPages--;
      }
      if (uri.path == '/task' && uri.queryParameters['status'] == 'pending') {
        data = _page(
          [_task('pending-$page', '待接受任务 $page', 'pending')],
          total: 10,
          page: page,
          pageSize: 1,
        );
      } else if (uri.path == '/task' &&
          uri.queryParameters['status'] == 'completed') {
        data = _page([
          _task('completed-1', '待确认任务 1', 'completed', creator: 'user-fixture'),
        ]);
      } else if (uri.path == '/task') {
        data = _page([_task('accepted-1', '第一页任务', 'accepted')]);
      } else if (uri.path == '/gift/exchanges/my') {
        data = _page([_exchange('my-exchange-1')]);
      } else if (uri.path == '/gift/exchanges/gift') {
        data = _page([_exchange('gift-exchange-1')]);
      } else if (uri.path == '/gift') {
        data = _page([_gift('gift-1', '礼物 1')]);
      }
      return utf8.encode(jsonEncode({'code': 0, 'data': data}));
    }
    if (uri.path == '/task' && uri.queryParameters['role'] == 'assignee') {
      assigneeCount++;
      final requestNumber = assigneeCount;
      if (holdFirstAssignee && requestNumber == 1) {
        _firstAssigneeGate = Completer<void>();
        await _firstAssigneeGate!.future;
      }
      data = paginationFixture
          ? _page(
              page == 1
                  ? [_task('accepted-1', '第一页任务', 'accepted')]
                  : [_task('accepted-2', '第二页任务', 'in_progress')],
              total: 2,
              page: page,
              pageSize: 1,
            )
          : _page(
              qualityFixture
                  ? [
                      _task('duplicate', '重复任务', 'accepted'),
                      _task('duplicate', '重复任务', 'accepted'),
                      _task('rejected', '拒绝任务', 'rejected'),
                    ]
                  : [
                      _task(
                        'task-fixture',
                        '真实任务标题 $requestNumber',
                        'accepted',
                      ),
                    ],
            );
    } else if ((qualityFixture || paginationFixture) &&
        uri.path == '/task' &&
        uri.queryParameters['status'] == 'pending') {
      data = paginationFixture
          ? _page(
              [_task('pending-$page', '待接受任务 $page', 'pending')],
              total: 2,
              page: page,
              pageSize: 1,
            )
          : _page([
              _task('duplicate', '重复任务', 'pending'),
              for (var i = 1; i < 5; i++)
                _task('pending-$i', '待接受任务 $i', 'pending'),
            ]);
    } else if ((qualityFixture || paginationFixture) &&
        uri.path == '/task' &&
        uri.queryParameters['status'] == 'completed') {
      data = paginationFixture
          ? _page(
              [
                _task(
                  'completed-$page',
                  '待确认任务 $page',
                  'completed',
                  creator: 'user-fixture',
                ),
              ],
              total: 2,
              page: page,
              pageSize: 1,
            )
          : _page([
              for (var i = 0; i < 5; i++)
                _task(
                  'completed-$i',
                  '待确认任务 $i',
                  'completed',
                  creator: 'user-fixture',
                ),
            ]);
    } else if (uri.path == '/gift') {
      data = paginationFixture
          ? _page(
              [_gift('gift-$page', '礼物 $page')],
              total: 2,
              page: page,
              pageSize: 1,
            )
          : _page([
              for (var i = 0; i < (qualityFixture ? 6 : 1); i++)
                _gift(
                  i == 0 ? 'gift-fixture' : 'gift-$i',
                  i == 0 ? '真实愿望礼物' : '礼物 $i',
                ),
            ]);
    } else if ((qualityFixture || paginationFixture) &&
        uri.path == '/gift/exchanges/my') {
      data = paginationFixture
          ? _page(
              [_exchange('my-exchange-$page')],
              total: 2,
              page: page,
              pageSize: 1,
            )
          : _page([for (var i = 0; i < 3; i++) _exchange('exchange-$i')]);
    } else if ((qualityFixture || paginationFixture) &&
        uri.path == '/gift/exchanges/gift') {
      data = paginationFixture
          ? _page(
              [_exchange('gift-exchange-$page')],
              total: 2,
              page: page,
              pageSize: 1,
            )
          : _page([for (var i = 2; i < 5; i++) _exchange('exchange-$i')]);
    }
    return utf8.encode(jsonEncode({'code': 0, 'data': data}));
  }
}

Map<String, dynamic> _page(
  List<Map<String, dynamic>> items, {
  int? total,
  int page = 1,
  int pageSize = 50,
}) => {
  'list': items,
  'total': total ?? items.length,
  'page': page,
  'pageSize': pageSize,
};

class _FixtureHttpClient implements HttpClient {
  final _FixtureHttpOverrides fixture;

  _FixtureHttpClient(this.fixture);

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = const Duration(seconds: 3);

  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async =>
      _FixtureHttpRequest(fixture, url);

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _FixtureHttpRequest(fixture, url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixtureHttpRequest implements HttpClientRequest {
  final _FixtureHttpOverrides fixture;
  @override
  final Uri uri;

  _FixtureHttpRequest(this.fixture, this.uri);

  @override
  final HttpHeaders headers = _FixtureHttpHeaders();

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  bool persistentConnection = true;

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();

  @override
  Future<HttpClientResponse> close() async => _FixtureHttpResponse(
    await fixture.responseFor(uri),
    contentType: uri.path == '/uploads/avatar.png'
        ? 'image/png'
        : 'application/json; charset=utf-8',
  );

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixtureHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  final List<int> bytes;

  _FixtureHttpResponse(this.bytes, {required String contentType})
    : headers = _FixtureHttpHeaders.response(contentType);

  @override
  final HttpHeaders headers;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  String get reasonPhrase => 'OK';

  @override
  int get contentLength => bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  bool get persistentConnection => false;

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  X509Certificate? get certificate => null;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixtureHttpHeaders implements HttpHeaders {
  final Map<String, List<String>> values;

  _FixtureHttpHeaders() : values = {};
  _FixtureHttpHeaders.response(String contentType)
    : values = {
        HttpHeaders.contentTypeHeader: [contentType],
      };

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) =>
      values[name] = [value.toString()];

  @override
  void forEach(void Function(String name, List<String> values) action) =>
      values.forEach(action);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _task(
  String id,
  String title,
  String status, {
  String creator = 'partner-fixture',
}) => {
  'id': id,
  'coupleId': 'couple-fixture',
  'creatorId': creator,
  'assigneeId': 'user-fixture',
  'title': title,
  'category': 'romance',
  'points': 23,
  'status': status,
  'createdAt': '2026-06-12T00:00:00.000',
  'updatedAt': '2026-06-12T00:00:00.000',
};

Map<String, dynamic> _gift(String id, String name) => {
  'id': id,
  'coupleId': 'couple-fixture',
  'creatorId': 'partner-fixture',
  'name': name,
  'pointsCost': 0,
  'quantity': 1,
  'remainingQuantity': 1,
  'isActive': true,
  'createdAt': '2026-06-12T00:00:00.000',
  'updatedAt': '2026-06-12T00:00:00.000',
};

Map<String, dynamic> _exchange(String id) => {
  'id': id,
  'coupleId': 'couple-fixture',
  'userId': 'partner-fixture',
  'giftId': 'gift-fixture',
  'giftName': '真实愿望礼物',
  'pointsCost': 20,
  'quantity': 1,
  'status': 'pending',
  'createdAt': '2026-06-12T00:00:00.000',
  'updatedAt': '2026-06-12T00:00:00.000',
};
