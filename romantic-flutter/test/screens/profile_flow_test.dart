import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:romantic_app/core/config/app_config.dart';
import 'package:romantic_app/core/network/api_client.dart';
import 'package:romantic_app/models/couple.dart';
import 'package:romantic_app/models/points.dart';
import 'package:romantic_app/models/user.dart';
import 'package:romantic_app/providers/auth_provider.dart';
import 'package:romantic_app/providers/couple_provider.dart';
import 'package:romantic_app/providers/points_provider.dart';
import 'package:romantic_app/providers/user_provider.dart';
import 'package:romantic_app/screens/about/about_screen.dart';
import 'package:romantic_app/screens/me/me_screen.dart';
import 'package:romantic_app/theme/app_colors.dart';
import 'package:romantic_app/theme/app_theme.dart';
import 'package:romantic_app/widgets/content_state.dart';
import 'package:romantic_app/widgets/page_header.dart';

const _user = User(
  id: 'user-fixture',
  nickname: '小满',
  avatar: '/uploads/avatar.png',
);
const _couple = CoupleInfo(
  coupleId: 'couple-fixture',
  partnerId: 'partner-fixture',
  anniversary: '2026-06-01T00:00:00.000Z',
  boundAt: '2026-05-01T00:00:00.000Z',
  userNickname: '小满',
  partnerNickname: '阿屿',
  partnerAvatar: '/uploads/partner.png',
);
const _points = PointsBalance(balance: 731, totalEarned: 900, totalSpent: 169);

class _UserNotifier extends UserNotifier {
  _UserNotifier({this.fetchGate, this.updateGate}) {
    state = _user;
  }

  final Completer<void>? fetchGate;
  final Completer<void>? updateGate;
  int fetchCalls = 0;
  int updateCalls = 0;
  int clearCalls = 0;
  UpdateUserParams? lastUpdate;

  @override
  Future<User> fetchUserInfo() async {
    fetchCalls++;
    await fetchGate?.future;
    state = _user;
    return state!;
  }

  @override
  Future<User> updateProfile(UpdateUserParams params) async {
    updateCalls++;
    lastUpdate = params;
    await updateGate?.future;
    state = state!.copyWith(
      nickname: params.nickname ?? state!.nickname,
      avatar: params.avatar ?? state!.avatar,
    );
    return state!;
  }

  @override
  void clear() {
    clearCalls++;
    state = null;
  }
}

class _CoupleNotifier extends CoupleNotifier {
  _CoupleNotifier({
    bool bound = true,
    this.fetchGate,
    this.coupleAfterFetch,
    this.failFetch = false,
    CoupleInfo? initialCouple,
  }) {
    state = bound ? initialCouple ?? _couple : null;
  }

  final Completer<void>? fetchGate;
  Completer<void>? nextFetchGate;
  final CoupleInfo? coupleAfterFetch;
  final bool failFetch;
  int fetchCalls = 0;
  int anniversaryCalls = 0;
  int unbindCalls = 0;
  int clearCalls = 0;

  @override
  Future<CoupleInfo?> fetchCoupleInfo() async {
    fetchCalls++;
    final gate = nextFetchGate ?? fetchGate;
    nextFetchGate = null;
    await gate?.future;
    if (failFetch) throw Exception('情侣资料加载失败');
    if (coupleAfterFetch != null) state = coupleAfterFetch;
    return state;
  }

  @override
  Future<CoupleInfo> updateAnniversary(String anniversary) async {
    anniversaryCalls++;
    state = state!.copyWith(anniversary: anniversary);
    return state!;
  }

  @override
  Future<void> unbind() async {
    unbindCalls++;
    state = null;
  }

  @override
  void clear() {
    clearCalls++;
    state = null;
  }
}

class _PointsNotifier extends PointsNotifier {
  _PointsNotifier({this.incrementOnFetch = false}) {
    state = _points;
  }

  final bool incrementOnFetch;
  int fetchCalls = 0;
  int clearCalls = 0;

  @override
  Future<PointsBalance> fetchBalance() async {
    fetchCalls++;
    state = incrementOnFetch
        ? _points.copyWith(balance: _points.balance + fetchCalls)
        : _points;
    return state;
  }

  @override
  void clear() {
    clearCalls++;
    state = const PointsBalance();
  }
}

class _AuthNotifier extends AuthNotifier {
  _AuthNotifier({this.failLogout = false});
  final bool failLogout;
  int logoutCalls = 0;

  @override
  Future<void> logout() async {
    logoutCalls++;
    if (failLogout) throw Exception('退出服务不可用');
    state = const AuthState(isInitialized: true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixture = _ProfileHttpOverrides();
  final previousOverrides = HttpOverrides.current;
  const picker = MethodChannel('plugins.flutter.io/image_picker');
  const storage = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  late GoRouter router;

  setUpAll(() {
    HttpOverrides.global = fixture;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(picker, (call) async {
          fixture.pickerCalls++;
          fixture.pickerMethods.add(call.method);
          if (call.method == 'pickImage') return fixture.pickedImagePath;
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storage, (_) async => null);
  });

  tearDownAll(() {
    HttpOverrides.global = previousOverrides;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(picker, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storage, null);
  });

  setUp(() {
    fixture.reset();
    ApiClient.init(baseUrl: 'http://fixture.test');
  });

  tearDown(() {
    router.dispose();
  });

  Future<void> pumpProfile(
    WidgetTester tester, {
    _UserNotifier? user,
    _CoupleNotifier? couple,
    _PointsNotifier? points,
    _AuthNotifier? auth,
    Size size = const Size(390, 844),
    TextScaler scaler = TextScaler.noScaling,
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.binding.setSurfaceSize(size);
    router = GoRouter(
      initialLocation: '/me',
      routes: [
        GoRoute(path: '/me', builder: (_, _) => const MeScreen()),
        GoRoute(
          path: '/gift/exchanges',
          builder: (_, _) => const Scaffold(body: Text('兑换记录路由')),
        ),
        GoRoute(path: '/me/about', builder: (_, _) => const AboutScreen()),
        GoRoute(
          path: '/couple/bind',
          builder: (_, _) => const Scaffold(body: Text('绑定路由')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProvider.overrideWith((_) => user ?? _UserNotifier()),
          coupleProvider.overrideWith((_) => couple ?? _CoupleNotifier()),
          pointsProvider.overrideWith((_) => points ?? _PointsNotifier()),
          authProvider.overrideWith((_) => auth ?? _AuthNotifier()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: scaler),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('profile matches preview hierarchy with real values and routes', (
    tester,
  ) async {
    await pumpProfile(tester);
    await _pumpUntil(tester, find.text('积分账户'));

    expect(find.text('小满'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);
    expect(find.byType(PageHeader), findsNothing);
    expect(find.text('情侣空间'), findsNothing);
    final localStart = DateTime.parse(_couple.anniversary!).toLocal();
    final now = DateTime.now().toLocal();
    final expectedDays =
        DateTime(now.year, now.month, now.day)
            .difference(
              DateTime(localStart.year, localStart.month, localStart.day),
            )
            .inDays
            .clamp(0, 1 << 30) +
        1;
    expect(find.text('已和 TA 绑定 $expectedDays 天'), findsOneWidget);
    expect(find.textContaining('阿屿'), findsNothing);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('731'), findsOneWidget);
    expect(find.text('我的礼物'), findsOneWidget);
    expect(find.text('纪念日设置'), findsOneWidget);
    expect(find.text('关于 Romantic'), findsOneWidget);
    expect(find.text('退出登录'), findsOneWidget);
    expect(find.text('260'), findsNothing);
    expect(find.text('2026年6月1日'), findsNothing);
    expect(
      tester
          .widgetList<Container>(find.byType(Container))
          .map((widget) => widget.decoration)
          .whereType<BoxDecoration>()
          .where((decoration) => decoration.image != null)
          .map((decoration) => decoration.image!.image)
          .whereType<NetworkImage>()
          .map((image) => image.url),
      contains('${AppConfig.apiBaseUrl}/uploads/avatar.png'),
    );

    await tester.tap(find.text('我的礼物'));
    await tester.pumpAndSettle();
    expect(find.text('兑换记录路由'), findsOneWidget);
    router.go('/me');
    await tester.pumpAndSettle();
    await tester.tap(find.text('关于 Romantic'));
    await tester.pumpAndSettle();
    expect(find.text('设计理念'), findsOneWidget);
  });

  testWidgets(
    'nickname target is accessible and avatar upload updates profile',
    (tester) async {
      final user = _UserNotifier();
      await pumpProfile(tester, user: user);
      await _pumpUntil(tester, find.text('小满'));
      await tester.pumpAndSettle();

      final nicknameTarget = find.byTooltip('修改昵称');
      expect(tester.getSize(nicknameTarget).height, greaterThanOrEqualTo(48));
      final nicknameSemantics = tester.widgetList<Semantics>(
        find.descendant(of: nicknameTarget, matching: find.byType(Semantics)),
      );
      expect(
        nicknameSemantics.map((widget) => widget.properties.label),
        contains('修改昵称'),
      );
      await tester.tap(nicknameTarget);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '新昵称');
      await tester.tap(find.text('保存'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(user.lastUpdate?.nickname, '新昵称');

      await tester.runAsync(() async {
        await tester.tap(find.byTooltip('更换头像'));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();
      await _pumpUntilValue(tester, () => fixture.avatarUploadCalls, 1);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(fixture.pickerCalls, 1);
      expect(fixture.pickerMethods, contains('pickImage'));
      expect(fixture.avatarUploadCalls, 1);
      for (var i = 0; i < 20 && user.updateCalls < 2; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(user.updateCalls, 2);
      expect(user.lastUpdate?.avatar, '/uploads/new-avatar.png');
    },
  );

  testWidgets(
    'avatar cancel is no-op, failure reports, and duplicate taps lock',
    (tester) async {
      final updateGate = Completer<void>();
      final user = _UserNotifier(updateGate: updateGate);
      await pumpProfile(tester, user: user);
      await _pumpUntil(tester, find.text('积分账户'));
      await tester.pumpAndSettle();

      fixture.pickedImagePath = null;
      await tester.tap(find.byTooltip('更换头像'));
      await tester.pump();
      expect(fixture.avatarUploadCalls, 0);
      expect(user.updateCalls, 0);

      fixture.pickedImagePath = fixture.avatarFilePath;
      fixture.failAvatarUpload = true;
      await tester.runAsync(() async {
        await tester.tap(find.byTooltip('更换头像'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(find.textContaining('上传失败'), findsOneWidget);

      fixture.failAvatarUpload = false;
      await tester.runAsync(() async {
        await tester.tap(find.byTooltip('更换头像'));
        await tester.tap(find.byTooltip('更换头像'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(fixture.avatarUploadCalls, 2);
      updateGate.complete();
    },
  );

  testWidgets('anniversary, unbind and logout confirmations call notifiers', (
    tester,
  ) async {
    final couple = _CoupleNotifier();
    final auth = _AuthNotifier();
    await pumpProfile(tester, couple: couple, auth: auth);
    await _pumpUntil(tester, find.text('纪念日设置'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('纪念日设置'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('修改纪念日'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(couple.anniversaryCalls, 1);

    await tester.tap(find.text('纪念日设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('解除绑定'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认解绑'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(couple.unbindCalls, 1);

    await tester.tap(find.text('退出登录'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('确认退出'), findsOneWidget);
    await tester.tap(find.text('确认退出'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(auth.logoutCalls, 1);
  });

  testWidgets(
    'fetches couple first and refresh executes once with updated points',
    (tester) async {
      final couple = _CoupleNotifier(bound: false, coupleAfterFetch: _couple);
      final user = _UserNotifier();
      final points = _PointsNotifier(incrementOnFetch: true);
      await pumpProfile(tester, user: user, couple: couple, points: points);
      await _pumpUntil(tester, find.text('732'));
      expect(couple.fetchCalls, 1);
      expect(user.fetchCalls, 1);
      expect(points.fetchCalls, 1);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(couple.fetchCalls, 2);
      expect(user.fetchCalls, 2);
      expect(points.fetchCalls, 2);
      expect(find.text('733'), findsOneWidget);
    },
  );

  testWidgets(
    'couple resolution gates pending failed unbound and bound branches',
    (tester) async {
      final gate = Completer<void>();
      await pumpProfile(
        tester,
        user: _UserNotifier(),
        couple: _CoupleNotifier(fetchGate: gate),
      );

      expect(find.text('小满'), findsOneWidget);
      expect(find.text('正在确认情侣关系'), findsOneWidget);
      expect(find.text('还没有绑定另一半'), findsNothing);
      expect(find.text('积分账户'), findsNothing);
      expect(find.text('我的礼物'), findsNothing);
      expect(find.text('纪念日设置'), findsNothing);

      gate.complete();
      await _pumpUntil(tester, find.text('积分账户'));
      expect(find.text('情侣空间'), findsNothing);
      expect(find.text('我的礼物'), findsOneWidget);
      expect(find.text('纪念日设置'), findsOneWidget);

      router.dispose();
      await pumpProfile(
        tester,
        couple: _CoupleNotifier(bound: false, failFetch: true),
      );
      await _pumpUntil(tester, find.text('加载失败'));
      expect(find.text('还没有绑定另一半'), findsNothing);
      expect(find.text('积分账户'), findsNothing);
      expect(find.text('我的礼物'), findsNothing);
      expect(find.text('纪念日设置'), findsNothing);

      router.dispose();
      await pumpProfile(tester, couple: _CoupleNotifier(bound: false));
      await _pumpUntil(tester, find.text('小满'));
      expect(find.text('还没有绑定另一半'), findsNothing);
      expect(find.text('绑定后可一起完成任务赚积分'), findsNothing);
      expect(find.text('去绑定'), findsNothing);
      expect(find.text('积分账户'), findsNothing);
      expect(find.text('我的礼物'), findsNothing);
      expect(find.text('纪念日设置'), findsNothing);
    },
  );

  testWidgets('refresh preserves the resolved stale bound branch', (
    tester,
  ) async {
    final refreshGate = Completer<void>();
    final couple = _CoupleNotifier(fetchGate: refreshGate);
    await pumpProfile(tester, couple: couple);
    refreshGate.complete();
    await _pumpUntil(tester, find.text('积分账户'));
    await tester.pumpAndSettle();

    final secondGate = Completer<void>();
    couple.nextFetchGate = secondGate;
    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    unawaited(refresh.onRefresh());
    await tester.pump();

    expect(couple.fetchCalls, 2);
    expect(find.text('正在刷新个人资料'), findsOneWidget);
    expect(find.text('积分账户'), findsOneWidget);
    expect(find.text('我的礼物'), findsOneWidget);
    expect(find.text('纪念日设置'), findsOneWidget);
    expect(find.text('还没有绑定另一半'), findsNothing);

    secondGate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('shows loading error unbound and survives immediate disposal', (
    tester,
  ) async {
    final gate = Completer<void>();
    await pumpProfile(
      tester,
      user: _UserNotifier(fetchGate: gate),
      couple: _CoupleNotifier(fetchGate: gate),
    );
    expect(find.byType(ContentState), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    gate.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);

    router.dispose();
    await pumpProfile(
      tester,
      couple: _CoupleNotifier(bound: false, failFetch: true),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('还没有绑定另一半'), findsNothing);
    expect(find.text('加载失败'), findsOneWidget);
    expect(find.text('重新加载'), findsOneWidget);
  });

  testWidgets('dialogs and cross-action operations use one page lock', (
    tester,
  ) async {
    final updateGate = Completer<void>();
    final user = _UserNotifier(updateGate: updateGate);
    final couple = _CoupleNotifier();
    final auth = _AuthNotifier();
    await pumpProfile(tester, user: user, couple: couple, auth: auth);
    await _pumpUntil(tester, find.text('积分账户'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('修改昵称'));
    await tester.tap(find.byTooltip('修改昵称'), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField), '锁定昵称');
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.tap(find.text('退出登录'), warnIfMissed: false);
    await tester.pump();
    expect(user.updateCalls, 1);
    expect(auth.logoutCalls, 0);
    expect(find.text('确定要退出当前账号吗？'), findsNothing);
    updateGate.complete();
    await tester.pump();

    await tester.tap(find.text('纪念日设置'));
    await tester.tap(find.text('纪念日设置'), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('取消'));
  });

  testWidgets('logout failure reports and preserves provider state', (
    tester,
  ) async {
    final user = _UserNotifier();
    final couple = _CoupleNotifier();
    final points = _PointsNotifier();
    final auth = _AuthNotifier(failLogout: true);
    await pumpProfile(
      tester,
      user: user,
      couple: couple,
      points: points,
      auth: auth,
    );
    await _pumpUntil(tester, find.text('退出登录'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('退出登录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认退出'));
    await tester.pumpAndSettle();

    expect(find.textContaining('退出失败'), findsOneWidget);
    expect(user.clearCalls, 0);
    expect(couple.clearCalls, 0);
    expect(points.clearCalls, 0);
  });

  testWidgets('together days use inclusive local calendar dates', (
    tester,
  ) async {
    final now = DateTime.now().toLocal();
    final yesterdayLate = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(minutes: 30));
    final couple = _CoupleNotifier(
      initialCouple: _couple.copyWith(
        anniversary: yesterdayLate.toUtc().toIso8601String(),
      ),
    );
    await pumpProfile(tester, couple: couple);
    await _pumpUntil(tester, find.text('已和 TA 绑定 2 天'));

    expect(find.text('已和 TA 绑定 2 天'), findsOneWidget);
  });

  testWidgets(
    'about matches preview and remains usable on narrow scaled phone',
    (tester) async {
      await pumpProfile(
        tester,
        size: const Size(320, 700),
        scaler: const TextScaler.linear(1.6),
      );
      router.go('/me/about');
      await tester.pumpAndSettle();

      expect(find.text('Romantic'), findsOneWidget);
      expect(find.text('把情侣日常变成可珍藏的小事'), findsOneWidget);
      final logo = tester.widget<Container>(
        find.byKey(const ValueKey('about-heart-logo')),
      );
      final decoration = logo.decoration! as BoxDecoration;
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.color, AppColors.strawberrySoft);
      expect(find.text('设计理念'), findsOneWidget);
      expect(find.text('版本 1.0.0'), findsOneWidget);
      expect(find.text('隐私与使用说明'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('隐私与使用说明'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('隐私与使用说明'));
      await tester.pumpAndSettle();
      expect(find.text('暂未开放'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _pumpUntilValue(
  WidgetTester tester,
  int Function() value,
  int expected,
) async {
  for (var i = 0; i < 30 && value() != expected; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _ProfileHttpOverrides extends HttpOverrides {
  String? pickedImagePath;
  String? avatarFilePath;
  bool failAvatarUpload = false;
  int avatarUploadCalls = 0;
  int pickerCalls = 0;
  final pickerMethods = <String>[];

  void reset() {
    avatarUploadCalls = 0;
    pickerCalls = 0;
    pickerMethods.clear();
    failAvatarUpload = false;
    final file = File('${Directory.systemTemp.path}/profile-avatar.jpg');
    file.writeAsBytesSync([1, 2, 3]);
    avatarFilePath = file.path;
    pickedImagePath = avatarFilePath;
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _ProfileHttpClient(this);
}

class _ProfileHttpClient implements HttpClient {
  _ProfileHttpClient(this.fixture);
  final _ProfileHttpOverrides fixture;
  bool _autoUncompress = true;
  @override
  Duration idleTimeout = const Duration(seconds: 3);
  @override
  Duration? connectionTimeout;

  @override
  bool get autoUncompress => _autoUncompress;

  @override
  set autoUncompress(bool value) => _autoUncompress = value;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _ProfileRequest(fixture, method, url);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ProfileRequest implements HttpClientRequest {
  _ProfileRequest(this.fixture, this.method, this.uri);
  final _ProfileHttpOverrides fixture;
  @override
  final String method;
  @override
  final Uri uri;
  final _headers = _Headers();
  final _body = <int>[];

  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  bool persistentConnection = true;

  @override
  void add(List<int> data) => _body.addAll(data);

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final data in stream) {
      _body.addAll(data);
    }
  }

  @override
  Future<HttpClientResponse> close() async {
    if (uri.path == '/user/avatar') fixture.avatarUploadCalls++;
    if (uri.path.startsWith('/uploads/')) {
      return _ProfileResponse(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        ),
      );
    }
    if (uri.path == '/user/avatar' && fixture.failAvatarUpload) {
      return _ProfileResponse(
        utf8.encode(jsonEncode({'code': 500, 'message': '头像上传失败'})),
        statusCode: 500,
      );
    }
    final data = switch (uri.path) {
      '/task/stats' => {
        'total': 8,
        'completed': 5,
        'pending': 2,
        'inProgress': 1,
      },
      '/points/records' => {
        'list': <Object>[],
        'total': 0,
        'page': 1,
        'pageSize': 5,
      },
      '/user/avatar' => {'avatar': '/uploads/new-avatar.png'},
      _ => <String, Object?>{},
    };
    return _ProfileResponse(
      utf8.encode(jsonEncode({'code': 0, 'message': 'ok', 'data': data})),
    );
  }

  @override
  HttpHeaders get headers => _headers;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ProfileResponse extends Stream<List<int>> implements HttpClientResponse {
  _ProfileResponse(this.bytes, {this.statusCode = 200});
  final List<int> bytes;

  @override
  final int statusCode;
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
  String get reasonPhrase => 'OK';
  @override
  HttpHeaders get headers => _Headers();
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Headers implements HttpHeaders {
  final Map<String, List<String>> values = {
    HttpHeaders.contentTypeHeader: ['application/json; charset=utf-8'],
  };

  @override
  ContentType? contentType = ContentType.json;

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) =>
      values.putIfAbsent(name, () => []).add(value.toString());

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) =>
      values[name] = [value.toString()];

  @override
  void forEach(void Function(String name, List<String> values) action) =>
      values.forEach(action);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
