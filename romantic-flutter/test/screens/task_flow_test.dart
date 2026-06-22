import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:romantic_app/core/network/api_client.dart';
import 'package:romantic_app/models/couple.dart';
import 'package:romantic_app/models/user.dart';
import 'package:romantic_app/providers/couple_provider.dart';
import 'package:romantic_app/providers/user_provider.dart';
import 'package:romantic_app/screens/task/task_create_screen.dart';
import 'package:romantic_app/screens/task/task_detail_screen.dart';
import 'package:romantic_app/screens/task/task_screen.dart';
import 'package:romantic_app/theme/app_theme.dart';
import 'package:romantic_app/widgets/progress_stepper.dart';
import 'package:romantic_app/widgets/romantic_button.dart';

class _CoupleNotifier extends CoupleNotifier {
  _CoupleNotifier([CoupleInfo? value = couple]) {
    state = value;
  }

  void setFixture(CoupleInfo? value) => state = value;
}

class _UserNotifier extends UserNotifier {
  _UserNotifier() {
    state = const User(id: 'user-fixture', nickname: '小满');
  }
}

const couple = CoupleInfo(
  coupleId: 'couple-fixture',
  partnerId: 'partner-fixture',
  boundAt: '2026-06-01T00:00:00.000Z',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixture = _TaskHttpOverrides();
  final previousOverrides = HttpOverrides.current;
  const storage = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  late GoRouter router;
  late _CoupleNotifier coupleNotifier;

  setUpAll(() {
    HttpOverrides.global = fixture;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storage, (_) async => null);
  });

  tearDownAll(() {
    HttpOverrides.global = previousOverrides;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storage, null);
  });

  setUp(() {
    fixture.reset();
    ApiClient.init(baseUrl: 'http://fixture.test');
  });

  tearDown(() => router.dispose());

  Future<void> pumpRoute(
    WidgetTester tester,
    String location, {
    bool bound = true,
    TextScaler textScaler = TextScaler.noScaling,
    Size size = const Size(390, 844),
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.binding.setSurfaceSize(size);
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/task', builder: (_, _) => const TaskScreen()),
        GoRoute(
          path: '/task/create',
          builder: (_, _) => const TaskCreateScreen(),
        ),
        GoRoute(
          path: '/task/:id',
          builder: (_, state) =>
              TaskDetailScreen(taskId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/couple/bind',
          builder: (_, _) => const Scaffold(body: Text('绑定路由')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coupleProvider.overrideWith(
            (_) => coupleNotifier = _CoupleNotifier(bound ? couple : null),
          ),
          userProvider.overrideWith((_) => _UserNotifier()),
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

  testWidgets('task list matches preview hierarchy and status filters', (
    tester,
  ) async {
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('真实任务标题'));

    expect(find.text('把爱变成可完成的小事'), findsOneWidget);
    expect(find.text('任务中心'), findsWidgets);
    expect(find.byKey(const ValueKey('task-create-fab')), findsOneWidget);
    expect(find.text('新建'), findsNothing);
    expect(
      find.byKey(const ValueKey('task-status-segmented-filter')),
      findsOne,
    );
    expect(find.text('待完成'), findsOneWidget);
    expect(find.text('待确认'), findsOneWidget);
    expect(find.text('已完成'), findsOneWidget);
    expect(find.text('+20 积分'), findsOneWidget);

    await tester.tap(find.text('待确认'));
    await tester.pump();
    await _pumpUntil(tester, find.text('待确认任务'));
    expect(fixture.lastListStatus, 'completed');
  });

  testWidgets(
    '待完成 merges pending accepted and in progress without duplicates',
    (tester) async {
      fixture.multiStatusList = true;
      await pumpRoute(tester, '/task');
      await _pumpUntilCount(tester, () => fixture.listCalls, 3);

      expect(find.text('待接受任务'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('进行中任务'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('进行中任务'), findsOneWidget);
      expect(
        fixture.requestedStatuses,
        containsAll(['pending', 'accepted', 'in_progress']),
      );
      expect(find.text('重复任务'), findsOneWidget);
    },
  );

  testWidgets(
    'history tab includes confirmed rejected and cancelled displays',
    (tester) async {
      fixture.multiStatusList = true;
      await pumpRoute(tester, '/task');
      await _pumpUntil(tester, find.text('待接受任务'));
      await tester.tap(find.text('已完成'));
      await _pumpUntilCount(tester, () => fixture.listCalls, 6);

      expect(find.text('已完成任务'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('已取消任务'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('已取消任务'), findsOneWidget);
      expect(find.text('已取消'), findsOneWidget);
    },
  );

  testWidgets('task list exposes create/detail routes and action dialog', (
    tester,
  ) async {
    fixture.listTaskStatus = 'completed';
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('真实任务标题'));

    expect(find.byKey(const ValueKey('task-create-fab')), findsOneWidget);
    expect(find.text('新建'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('task-create-fab')));
    await tester.pumpAndSettle();
    expect(find.text('新建任务'), findsOneWidget);

    router.go('/task');
    await tester.pump();
    await _pumpUntil(tester, find.text('真实任务标题'));
    await tester.tap(find.text('真实任务标题'));
    await tester.pump();
    await _pumpUntil(tester, find.text('任务详情'));
    expect(find.text('真实任务说明'), findsOneWidget);
  });

  testWidgets('task list renders unbound, loading, error and empty states', (
    tester,
  ) async {
    await pumpRoute(tester, '/task', bound: false);
    expect(find.text('还没有绑定另一半'), findsOneWidget);

    fixture.holdList = true;
    await pumpRoute(tester, '/task');
    await _pumpUntilCount(tester, () => fixture.listCalls, 1);
    expect(find.text('正在加载任务'), findsOneWidget);
    fixture.releaseList();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    fixture.failList = true;
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('加载失败'));
    expect(find.text('重新加载'), findsOneWidget);

    fixture.failList = false;
    fixture.emptyList = true;
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('暂无任务'));
  });

  testWidgets('latest task list request wins and disposal is safe', (
    tester,
  ) async {
    fixture.holdFirstList = true;
    await pumpRoute(tester, '/task');
    await _pumpUntilCount(tester, () => fixture.listCalls, 3);
    await tester.tap(find.text('待确认'));
    await _pumpUntilCount(tester, () => fixture.listCalls, 4);
    expect(find.text('待确认任务'), findsOneWidget);
    fixture.releaseFirstList();
    await tester.pump();
    expect(find.text('待确认任务'), findsOneWidget);

    router.go('/task/create');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('list actions reach every PATCH endpoint and rejection payload', (
    tester,
  ) async {
    for (final scenario in [
      ('pending', 'partner-fixture', 'user-fixture', '接受', 'accept'),
      ('pending', 'partner-fixture', 'user-fixture', '拒绝', 'reject'),
      ('pending', 'user-fixture', 'partner-fixture', '取消', 'cancel'),
      ('accepted', 'partner-fixture', 'user-fixture', '开始', 'start'),
      ('in_progress', 'partner-fixture', 'user-fixture', '完成', 'complete'),
      ('completed', 'user-fixture', 'partner-fixture', '确认', 'confirm'),
      ('completed', 'user-fixture', 'partner-fixture', '拒绝', 'reject'),
    ]) {
      fixture.singleTask = fixture.task(
        '${scenario.$5}任务',
        scenario.$1,
        creatorId: scenario.$2,
        assigneeId: scenario.$3,
      );
      await pumpRoute(tester, scenario.$1 == 'completed' ? '/task' : '/task');
      if (scenario.$1 == 'completed') {
        await _pumpUntil(tester, find.text('待确认'));
        await tester.tap(find.text('待确认'));
      }
      await _pumpUntil(tester, find.text('${scenario.$5}任务'));
      expect(
        find.byKey(ValueKey('task-action-row-${fixture.singleTask!['id']}')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text(scenario.$4));
      final actionButtonRect = tester.getRect(
        find.ancestor(
          of: find.text(scenario.$4),
          matching: find.byType(RomanticButton),
        ),
      );
      expect(actionButtonRect.height, lessThanOrEqualTo(40));
      await tester.tap(find.text(scenario.$4));
      if (scenario.$5 == 'reject') {
        await tester.pumpAndSettle();
        expect(find.text('拒绝任务'), findsOneWidget);
        await tester.enterText(find.byType(TextField).last, '不合适');
        await tester.tap(find.text('确认拒绝'));
        await tester.pumpAndSettle();
      }
      await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
      expect(fixture.patchPaths.last, endsWith('/${scenario.$5}'));
      if (scenario.$5 == 'reject') {
        expect(fixture.lastPatchBody?['reason'], '不合适');
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      fixture.patchPaths.clear();
    }
  });

  testWidgets('pull to refresh issues a fresh active-group fetch', (
    tester,
  ) async {
    fixture.multiStatusList = true;
    await pumpRoute(tester, '/task');
    await _pumpUntilCount(tester, () => fixture.listCalls, 3);
    final before = fixture.listCalls;
    await tester.drag(
      find.byKey(const ValueKey('task-list-scroll')),
      const Offset(0, 500),
    );
    await tester.pump();
    await _pumpUntilCount(tester, () => fixture.listCalls, before + 3);
  });

  testWidgets('list loads grouped next pages with bounded requests', (
    tester,
  ) async {
    fixture.paginatedList = true;
    await pumpRoute(tester, '/task');
    await _pumpUntilCount(tester, () => fixture.listCalls, 3);

    await tester.scrollUntilVisible(
      find.text('加载更多'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('加载更多'));
    await tester.pump();
    await tester.tap(find.text('加载更多'));
    await _pumpUntilCount(tester, () => fixture.listCalls, 6);

    expect(fixture.requestedPages.where((page) => page == 2), hasLength(3));
    expect(find.text('pending 第 2 页'), findsOneWidget);
  });

  testWidgets('load-more failure preserves tasks and retries failed page', (
    tester,
  ) async {
    fixture.paginatedList = true;
    fixture.failStatusPages.add('accepted:2');
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('pending 第 1 页'));
    await tester.scrollUntilVisible(
      find.text('加载更多'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('加载更多'));
    await tester.pump();

    await tester.tap(find.text('加载更多'));
    await _pumpUntil(tester, find.text('加载更多失败'));
    expect(find.text('pending 第 1 页'), findsOneWidget);
    expect(find.text('任务列表暂时无法加载'), findsNothing);

    fixture.failStatusPages.clear();
    await tester.tap(find.text('重试加载'));
    await _pumpUntilCount(tester, () => fixture.listCalls, 9);
    await tester.scrollUntilVisible(
      find.text('accepted 第 2 页'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('accepted 第 2 页'), findsOneWidget);
    expect(
      fixture.requestedPages.where((page) => page == 2).length,
      greaterThanOrEqualTo(6),
    );
  });

  testWidgets('list formats UTC timestamps in local timezone', (tester) async {
    const utcDeadline = '2030-01-02T03:04:00.000Z';
    fixture.singleTask = {
      ...fixture.task('本地时间任务', 'pending'),
      'deadline': utcDeadline,
    };
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('本地时间任务'));

    expect(
      find.textContaining('截止 ${_expectedShortLocal(utcDeadline)}'),
      findsOneWidget,
    );
  });

  testWidgets('tab failure clears stale tasks and always shows error', (
    tester,
  ) async {
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('真实任务标题'));
    fixture.failStatuses.add('completed');

    await tester.tap(find.text('待确认'));
    await tester.pump();
    expect(find.text('真实任务标题'), findsNothing);
    await _pumpUntil(tester, find.text('加载失败'));
    expect(find.text('任务列表暂时无法加载'), findsOneWidget);
  });

  testWidgets('list prevents duplicate task actions while request is active', (
    tester,
  ) async {
    fixture.holdPatch = true;
    fixture.singleTask = fixture.task('防重复任务', 'accepted');
    await pumpRoute(tester, '/task');
    await _pumpUntil(tester, find.text('防重复任务'));

    await tester.tap(find.text('开始'));
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    await tester.tap(find.text('开始'), warnIfMissed: false);
    expect(fixture.patchPaths, hasLength(1));
    fixture.releasePatch();
    await _pumpUntilCount(tester, () => fixture.listCalls, 6);
  });

  testWidgets('list fetches once when couple changes from null to bound', (
    tester,
  ) async {
    await pumpRoute(tester, '/task', bound: false);
    expect(fixture.listCalls, 0);

    coupleNotifier.setFixture(couple);
    await _pumpUntilCount(tester, () => fixture.listCalls, 3);
    expect(fixture.listCalls, 3);
    await _pumpUntil(tester, find.text('真实任务标题'));
  });

  testWidgets('create page has paper sections, controls and validation', (
    tester,
  ) async {
    await pumpRoute(tester, '/task/create');
    expect(find.text('设定一个小小的甜蜜挑战'), findsOneWidget);
    expect(find.text('新建任务'), findsOneWidget);
    final appBarBottom = tester.getBottomLeft(find.text('创建任务')).dy;
    final headerTop = tester.getTopLeft(find.text('设定一个小小的甜蜜挑战')).dy;
    expect(headerTop, greaterThanOrEqualTo(appBarBottom + 8));
    expect(headerTop, lessThan(90));
    expect(find.byKey(const ValueKey('task-title-field')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('task-description-field')),
      findsOneWidget,
    );
    expect(find.text('任务分类'), findsOneWidget);
    expect(find.text('奖励积分'), findsOneWidget);
    expect(find.text('截止时间'), findsOneWidget);
    expect(find.text('最多 120 字'), findsOneWidget);
    expect(find.text('保存任务'), findsOneWidget);

    await tester.ensureVisible(find.text('保存任务'));
    await tester.tap(find.text('保存任务'));
    await tester.pump();
    expect(find.text('请输入任务标题'), findsOneWidget);
  });

  testWidgets('create submits real values including deadline and pops', (
    tester,
  ) async {
    await pumpRoute(tester, '/task');
    router.push('/task/create');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('task-title-field')),
      '一起看星星',
    );
    final romanceChip = find.widgetWithText(ChoiceChip, '浪漫');
    await tester.ensureVisible(romanceChip);
    await tester.tap(romanceChip);
    await tester.ensureVisible(
      find.byKey(const ValueKey('task-deadline-control')),
    );
    await tester.tap(find.byKey(const ValueKey('task-deadline-control')));
    await tester.pumpAndSettle();
    final selectedLocalDate = DateTime.now().add(const Duration(days: 1));
    Navigator.of(
      tester.element(find.byType(DatePickerDialog)),
    ).pop(selectedLocalDate);
    await _pumpUntil(tester, find.byType(TimePickerDialog));
    Navigator.of(
      tester.element(find.byType(TimePickerDialog)),
    ).pop(const TimeOfDay(hour: 21, minute: 45));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('保存任务'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存任务'));
    await _pumpUntilCount(tester, () => fixture.createCalls, 1);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/task');
    expect(fixture.lastCreatedTitle, '一起看星星');
    expect(fixture.lastCreatedCategory, 'romance');
    expect(fixture.lastCreatedDeadline, isNotNull);
    final expectedDeadline = DateTime(
      selectedLocalDate.year,
      selectedLocalDate.month,
      selectedLocalDate.day,
      21,
      45,
    ).toUtc().toIso8601String();
    expect(fixture.lastCreatedDeadline, expectedDeadline);
    expect(fixture.lastCreatedDeadline, endsWith('Z'));
  });

  testWidgets(
    'create limits description and disables duplicate submit while loading',
    (tester) async {
      fixture.holdCreate = true;
      await pumpRoute(tester, '/task');
      router.push('/task/create');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('task-title-field')),
        '任务',
      );
      await tester.enterText(
        find.byKey(const ValueKey('task-description-field')),
        List.filled(130, '甲').join(),
      );
      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey('task-description-field')),
            )
            .controller!
            .text
            .length,
        120,
      );
      await tester.ensureVisible(find.text('保存任务'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存任务'));
      await _pumpUntilCount(tester, () => fixture.createCalls, 1);
      await tester.tap(find.text('保存任务'));
      expect(fixture.createCalls, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      fixture.releaseCreate();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('create rejects a clearly past deadline', (tester) async {
    await pumpRoute(tester, '/task/create');
    await tester.ensureVisible(
      find.byKey(const ValueKey('task-deadline-control')),
    );
    await tester.tap(find.byKey(const ValueKey('task-deadline-control')));
    await tester.pumpAndSettle();
    Navigator.of(
      tester.element(find.byType(DatePickerDialog)),
    ).pop(DateTime.now());
    await _pumpUntil(tester, find.byType(TimePickerDialog));
    Navigator.of(
      tester.element(find.byType(TimePickerDialog)),
    ).pop(const TimeOfDay(hour: 0, minute: 0));
    await tester.pumpAndSettle();

    expect(find.text('截止时间必须晚于当前时间'), findsOneWidget);
  });

  testWidgets('create handles keyboard inset narrow scaled layout', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      '/task/create',
      size: const Size(320, 700),
      textScaler: const TextScaler.linear(2),
    );
    await tester.showKeyboard(
      find.byKey(const ValueKey('task-description-field')),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail shows hero metadata progress evidence and role actions', (
    tester,
  ) async {
    fixture.detailStatus = 'in_progress';
    await pumpRoute(tester, '/task/task-fixture');
    await _pumpUntil(tester, find.text('真实任务标题'));

    expect(find.text('进行中'), findsOneWidget);
    expect(find.text('真实任务说明'), findsOneWidget);
    expect(find.text('+20 积分'), findsOneWidget);
    expect(find.textContaining('截止时间'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('task-detail-info-card'))).width,
      greaterThan(300),
    );
    expect(find.text('发布人'), findsOneWidget);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('task-detail-creator-card')))
          .width,
      greaterThan(300),
    );
    expect(find.text('完成凭证'), findsOneWidget);
    expect(find.text('标记完成'), findsOneWidget);
    expect(find.byType(ProgressStepper), findsOneWidget);
  });

  testWidgets('detail formats UTC timestamps in local timezone', (
    tester,
  ) async {
    const utcDeadline = '2030-01-02T03:04:00.000Z';
    const utcCreatedAt = '2031-02-03T04:05:00.000Z';
    fixture.detailTask = {
      ...fixture.task('详情本地时间', 'in_progress'),
      'deadline': utcDeadline,
      'createdAt': utcCreatedAt,
    };
    await pumpRoute(tester, '/task/task-fixture');
    await _pumpUntil(tester, find.text('详情本地时间'));

    expect(
      find.text('截止时间 ${_expectedDetailLocal(utcDeadline)}'),
      findsOneWidget,
    );
    expect(
      find.text('TA · ${_expectedDetailLocal(utcCreatedAt)}'),
      findsOneWidget,
    );
  });

  testWidgets('detail handles loading error and narrow scaled layouts', (
    tester,
  ) async {
    fixture.holdDetail = true;
    await pumpRoute(tester, '/task/task-fixture');
    await tester.pump();
    expect(find.text('正在加载任务详情'), findsOneWidget);
    fixture.releaseDetail();
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );

    fixture.failDetail = true;
    await pumpRoute(
      tester,
      '/task/task-fixture',
      size: const Size(320, 700),
      textScaler: const TextScaler.linear(2),
    );
    await _pumpUntil(tester, find.text('加载失败'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail exposes role actions, reject reason and PATCH payloads', (
    tester,
  ) async {
    for (final scenario in [
      ('pending', 'partner-fixture', 'user-fixture', '接受任务', 'accept'),
      ('pending', 'partner-fixture', 'user-fixture', '拒绝', 'reject'),
      ('pending', 'user-fixture', 'partner-fixture', '取消任务', 'cancel'),
      ('accepted', 'partner-fixture', 'user-fixture', '开始执行', 'start'),
      ('in_progress', 'partner-fixture', 'user-fixture', '标记完成', 'complete'),
      ('completed', 'user-fixture', 'partner-fixture', '确认完成', 'confirm'),
    ]) {
      fixture.detailTask = fixture.task(
        '详情动作',
        scenario.$1,
        creatorId: scenario.$2,
        assigneeId: scenario.$3,
      );
      await pumpRoute(tester, '/task/task-fixture');
      await _pumpUntil(tester, find.text('详情动作'));
      await tester.ensureVisible(find.text(scenario.$4));
      await tester.tap(find.text(scenario.$4));
      if (scenario.$5 == 'reject') {
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '详情拒绝原因');
        await tester.tap(find.text('确认拒绝'));
        await tester.pumpAndSettle();
      }
      await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
      expect(fixture.patchPaths.last, endsWith('/${scenario.$5}'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      fixture.patchPaths.clear();
    }
  });

  testWidgets(
    'detail latest fetch wins and disposal during fetch/action is safe',
    (tester) async {
      fixture.holdDetail = true;
      await pumpRoute(tester, '/task/task-fixture');
      await _pumpUntilCount(tester, () => fixture.detailCalls, 1);
      router.go('/task');
      fixture.releaseDetail();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'detail surfaces post-action refresh failure and blocks repeats',
    (tester) async {
      fixture.detailTask = fixture.task('刷新失败任务', 'accepted');
      fixture.failDetailAfterPatch = true;
      await pumpRoute(tester, '/task/task-fixture');
      await _pumpUntil(tester, find.text('刷新失败任务'));

      await tester.ensureVisible(find.text('开始执行'));
      await tester.tap(find.text('开始执行'));
      await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
      await _pumpUntil(tester, find.text('任务状态刷新失败'));
      expect(find.text('进行中'), findsOneWidget);
      expect(find.text('开始执行'), findsNothing);
      expect(find.text('重试刷新'), findsOneWidget);
    },
  );

  testWidgets('detail disposal during action is safe', (tester) async {
    fixture.detailTask = fixture.task('动作销毁任务', 'accepted');
    fixture.holdPatch = true;
    await pumpRoute(tester, '/task/task-fixture');
    await _pumpUntil(tester, find.text('动作销毁任务'));
    await tester.ensureVisible(find.text('开始执行'));

    await tester.tap(find.text('开始执行'));
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    fixture.releasePatch();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('progress stepper clamps invalid current step', (tester) async {
    await pumpRoute(tester, '/task', bound: false);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ProgressStepper(currentStep: -3),
              ProgressStepper(currentStep: 99),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(ProgressStepper).first).label,
      contains('任务进度 1/5'),
    );
    expect(
      tester.getSemantics(find.byType(ProgressStepper).last).label,
      contains('任务进度 5/5'),
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 25));
  }
  expect(finder, findsWidgets);
}

String _expectedShortLocal(String value) {
  final date = DateTime.parse(value).toLocal();
  return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

String _expectedDetailLocal(String value) {
  final date = DateTime.parse(value).toLocal();
  return '${date.year}/${date.month}/${date.day} '
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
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
    await tester.pump(const Duration(milliseconds: 25));
  }
  expect(value(), greaterThanOrEqualTo(expected));
}

class _TaskHttpOverrides extends HttpOverrides {
  bool holdList = false;
  bool holdFirstList = false;
  bool failList = false;
  bool emptyList = false;
  bool holdDetail = false;
  bool holdCreate = false;
  bool failDetail = false;
  bool multiStatusList = false;
  bool paginatedList = false;
  bool holdPatch = false;
  bool failDetailAfterPatch = false;
  final failStatuses = <String>{};
  final failStatusPages = <String>{};
  String listTaskStatus = 'pending';
  String detailStatus = 'in_progress';
  Map<String, dynamic>? singleTask;
  Map<String, dynamic>? detailTask;
  final requestedStatuses = <String>[];
  final requestedPages = <int>[];
  final patchPaths = <String>[];
  Map<String, dynamic>? lastPatchBody;
  String? lastListStatus;
  String? lastCreatedTitle;
  String? lastCreatedCategory;
  String? lastCreatedDeadline;
  int listCalls = 0;
  int createCalls = 0;
  int detailCalls = 0;
  Completer<void>? _listGate;
  Completer<void>? _firstListGate;
  Completer<void>? _detailGate;
  Completer<void>? _createGate;
  Completer<void>? _patchGate;

  void reset() {
    holdList = false;
    holdFirstList = false;
    failList = false;
    emptyList = false;
    holdDetail = false;
    holdCreate = false;
    failDetail = false;
    multiStatusList = false;
    paginatedList = false;
    holdPatch = false;
    failDetailAfterPatch = false;
    failStatuses.clear();
    failStatusPages.clear();
    listTaskStatus = 'pending';
    detailStatus = 'in_progress';
    singleTask = null;
    detailTask = null;
    requestedStatuses.clear();
    requestedPages.clear();
    patchPaths.clear();
    lastPatchBody = null;
    lastListStatus = null;
    lastCreatedTitle = null;
    lastCreatedCategory = null;
    lastCreatedDeadline = null;
    listCalls = 0;
    createCalls = 0;
    detailCalls = 0;
    _listGate = null;
    _firstListGate = null;
    _detailGate = null;
    _createGate = null;
    _patchGate = null;
  }

  void releaseList() {
    holdList = false;
    _listGate?.complete();
  }

  void releaseFirstList() => _firstListGate?.complete();
  void releaseDetail() {
    holdDetail = false;
    _detailGate?.complete();
  }

  void releaseCreate() {
    holdCreate = false;
    _createGate?.complete();
  }

  void releasePatch() {
    holdPatch = false;
    _patchGate?.complete();
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _TaskHttpClient(this);

  Future<_FixtureResponseData> respond(
    String method,
    Uri uri,
    List<int> body,
  ) async {
    if (uri.path == '/task' && method == 'GET') {
      listCalls++;
      lastListStatus = uri.queryParameters['status'];
      final page = int.parse(uri.queryParameters['page'] ?? '1');
      requestedStatuses.add(lastListStatus ?? 'all');
      requestedPages.add(page);
      if (holdList) {
        _listGate ??= Completer<void>();
        await _listGate!.future;
      }
      if (holdFirstList && listCalls == 1) {
        _firstListGate = Completer<void>();
        await _firstListGate!.future;
      }
      if (failList ||
          failStatuses.contains(lastListStatus) ||
          failStatusPages.contains('$lastListStatus:$page')) {
        return _FixtureResponseData(200, {
          'code': 500,
          'message': '列表失败',
          'data': null,
        });
      }
      final status = lastListStatus ?? listTaskStatus;
      if (paginatedList) {
        return _ok({
          'list': [task('$status 第 $page 页', status, id: '$status-$page')],
          'total': 2,
          'page': page,
          'pageSize': 1,
        });
      }
      final multiTask = switch (status) {
        'pending' => task('待接受任务', status, id: status),
        'accepted' => task('已接受任务', status, id: status),
        'in_progress' => task('进行中任务', status, id: status),
        'confirmed' => task('已完成任务', status, id: status),
        'rejected' => task('已拒绝任务', status, id: status),
        'cancelled' => task('已取消任务', status, id: status),
        _ => task('待确认任务', status, id: status),
      };
      return _ok({
        'list': emptyList
            ? <dynamic>[]
            : singleTask != null
            ? [singleTask]
            : multiStatusList
            ? [
                multiTask,
                if (status == 'pending') task('重复任务', status, id: 'duplicate'),
                if (status == 'accepted') task('重复任务', status, id: 'duplicate'),
              ]
            : [_task(status == 'completed' ? '待确认任务' : '真实任务标题', status)],
        'total': emptyList ? 0 : 1,
        'page': 1,
        'pageSize': 50,
      });
    }
    if (uri.path == '/task' && method == 'POST') {
      createCalls++;
      if (holdCreate) {
        _createGate = Completer<void>();
        await _createGate!.future;
      }
      final data = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
      lastCreatedTitle = data['title'] as String?;
      lastCreatedCategory = data['category'] as String?;
      lastCreatedDeadline = data['deadline'] as String?;
      return _ok(_task(lastCreatedTitle ?? '新任务', 'pending'));
    }
    if (uri.path == '/task/task-fixture' && method == 'GET') {
      detailCalls++;
      if (holdDetail) {
        _detailGate = Completer<void>();
        await _detailGate!.future;
      }
      if (failDetail || (failDetailAfterPatch && patchPaths.isNotEmpty)) {
        return _FixtureResponseData(200, {
          'code': 500,
          'message': '详情失败',
          'data': null,
        });
      }
      return _ok(detailTask ?? _task('真实任务标题', detailStatus));
    }
    if (uri.path.startsWith('/task/task-fixture/') && method == 'PATCH') {
      patchPaths.add(uri.path);
      if (holdPatch) {
        _patchGate ??= Completer<void>();
        await _patchGate!.future;
      }
      lastPatchBody = body.isEmpty
          ? null
          : jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
      final action = uri.pathSegments.last;
      final status = switch (action) {
        'accept' => 'accepted',
        'start' => 'in_progress',
        'complete' => 'completed',
        'confirm' => 'confirmed',
        'reject' => 'rejected',
        'cancel' => 'cancelled',
        _ => detailStatus,
      };
      return _ok(task(detailTask?['title'] as String? ?? '真实任务标题', status));
    }
    return _ok(null);
  }

  _FixtureResponseData _ok(dynamic data) =>
      _FixtureResponseData(200, {'code': 0, 'data': data});

  Map<String, dynamic> _task(String title, String status) => {
    'id': 'task-fixture',
    'coupleId': 'couple-fixture',
    'creatorId': status == 'completed' ? 'user-fixture' : 'partner-fixture',
    'assigneeId': 'user-fixture',
    'title': title,
    'description': '真实任务说明',
    'category': 'romance',
    'points': 20,
    'status': status,
    'deadline': '2026-06-14T21:30:00.000Z',
    'createdAt': '2026-06-14T10:42:00.000Z',
    'updatedAt': '2026-06-14T10:42:00.000Z',
  };

  Map<String, dynamic> task(
    String title,
    String status, {
    String id = 'task-fixture',
    String creatorId = 'partner-fixture',
    String assigneeId = 'user-fixture',
  }) => {
    ..._task(title, status),
    'id': id,
    'creatorId': creatorId,
    'assigneeId': assigneeId,
  };
}

class _FixtureResponseData {
  final int statusCode;
  final dynamic data;
  const _FixtureResponseData(this.statusCode, this.data);
}

class _TaskHttpClient implements HttpClient {
  final _TaskHttpOverrides fixture;
  _TaskHttpClient(this.fixture);
  @override
  Duration idleTimeout = const Duration(seconds: 3);
  @override
  Duration? connectionTimeout;
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _TaskHttpRequest(fixture, method, url);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);
  @override
  void close({bool force = false}) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TaskHttpRequest implements HttpClientRequest {
  final _TaskHttpOverrides fixture;
  @override
  final String method;
  @override
  final Uri uri;
  final _body = <int>[];
  _TaskHttpRequest(this.fixture, this.method, this.uri);
  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  bool persistentConnection = true;
  @override
  final HttpHeaders headers = _TaskHeaders();
  @override
  void add(List<int> data) => _body.addAll(data);
  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final data in stream) {
      _body.addAll(data);
    }
  }

  @override
  Future<HttpClientResponse> close() async =>
      _TaskHttpResponse(await fixture.respond(method, uri, _body));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TaskHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  final _FixtureResponseData response;
  late final List<int> bytes = utf8.encode(jsonEncode(response.data));
  _TaskHttpResponse(this.response);
  @override
  int get statusCode => response.statusCode;
  @override
  int get contentLength => bytes.length;
  @override
  String get reasonPhrase => statusCode == 200 ? 'OK' : 'Error';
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
  final HttpHeaders headers = _TaskHeaders();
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

class _TaskHeaders implements HttpHeaders {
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
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
