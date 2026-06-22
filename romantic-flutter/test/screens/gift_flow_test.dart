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
import 'package:romantic_app/screens/gift/exchanges_screen.dart';
import 'package:romantic_app/screens/gift/gift_create_screen.dart';
import 'package:romantic_app/screens/gift/gift_detail_screen.dart';
import 'package:romantic_app/screens/gift/gift_screen.dart';
import 'package:romantic_app/services/gift_service.dart';
import 'package:romantic_app/theme/app_theme.dart';
import 'package:romantic_app/widgets/icon_well.dart';
import 'package:romantic_app/widgets/page_header.dart';
import 'package:romantic_app/widgets/romantic_button.dart';
import 'package:romantic_app/widgets/romantic_card.dart';

class _CoupleNotifier extends CoupleNotifier {
  _CoupleNotifier(bool bound) {
    state = bound
        ? const CoupleInfo(
            coupleId: 'couple-fixture',
            partnerId: 'partner-fixture',
            boundAt: '2026-06-01T00:00:00.000Z',
          )
        : null;
  }
}

class _UserNotifier extends UserNotifier {
  _UserNotifier([User? user = const User(id: 'user-fixture', nickname: '小满')])
    : super() {
    state = user;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixture = _GiftHttpOverrides();
  final previousOverrides = HttpOverrides.current;
  const storage = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const imagePicker = MethodChannel('plugins.flutter.io/image_picker');
  late GoRouter router;

  setUpAll(() {
    HttpOverrides.global = fixture;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storage, (_) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(imagePicker, (call) async {
          if (fixture.pickerThrows) {
            throw PlatformException(code: 'photo_access_denied');
          }
          if (call.method == 'pickImage') return fixture.pickedImagePath;
          return null;
        });
  });
  tearDownAll(() {
    HttpOverrides.global = previousOverrides;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storage, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(imagePicker, null);
  });
  setUp(() {
    fixture.reset();
    ApiClient.init(baseUrl: 'http://fixture.test');
  });
  tearDown(() {
    router.dispose();
  });

  Future<void> pumpRoute(
    WidgetTester tester,
    String location, {
    bool bound = true,
    _UserNotifier? user,
    Size size = const Size(390, 844),
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.binding.setSurfaceSize(size);
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/gift', builder: (_, _) => const GiftScreen()),
        GoRoute(
          path: '/gift/create',
          builder: (_, _) => const GiftCreateScreen(),
        ),
        GoRoute(
          path: '/gift/exchanges',
          builder: (_, _) => const ExchangesScreen(),
        ),
        GoRoute(
          path: '/gift/:id',
          builder: (_, state) =>
              GiftDetailScreen(giftId: state.pathParameters['id']!),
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
          coupleProvider.overrideWith((_) => _CoupleNotifier(bound)),
          userProvider.overrideWith((_) => user ?? _UserNotifier()),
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

  testWidgets('gift list matches preview hierarchy and real data', (
    tester,
  ) async {
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('真实甜品券'));
    expect(find.text('愿望要被看见，也要知道还差多少'), findsOneWidget);
    expect(
      tester.widget<PageHeader>(find.byType(PageHeader)).eyebrow,
      '愿望要被看见，也要知道还差多少',
    );
    expect(tester.widget<PageHeader>(find.byType(PageHeader)).title, '礼物商城');
    expect(find.text('我的积分'), findsOneWidget);
    expect(find.text('260'), findsOneWidget);
    expect(find.text('待确认'), findsWidgets);
    expect(find.text('可兑换'), findsOneWidget);
    expect(find.byKey(const ValueKey('gift-create-fab')), findsOneWidget);
    expect(find.text('添加'), findsNothing);
    final balanceCard = find.byKey(const ValueKey('gift-balance-card'));
    expect(tester.widget(balanceCard), isA<RomanticCard>());
    final balanceIcon = find.descendant(
      of: balanceCard,
      matching: find.byType(IconWell),
    );
    final balanceLabel = find.descendant(
      of: balanceCard,
      matching: find.text('我的积分'),
    );
    final balanceValue = find.descendant(
      of: balanceCard,
      matching: find.text('260'),
    );
    expect(
      tester.getCenter(balanceIcon).dx,
      lessThan(tester.getCenter(balanceLabel).dx),
    );
    expect(
      tester.getCenter(balanceLabel).dx,
      lessThan(tester.getCenter(balanceValue).dx),
    );
    expect(find.textContaining('80 积分'), findsOneWidget);
    expect(find.byKey(const ValueKey('gift-available-grid')), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('gift-create-fab'))).label,
      contains('添加礼物'),
    );
    expect(find.text('查看兑换记录'), findsNothing);
  });

  testWidgets('gift list waits for user identity before showing role actions', (
    tester,
  ) async {
    fixture.includeConfirmed = true;
    final user = _UserNotifier(null);
    await pumpRoute(tester, '/gift', user: user);
    await _pumpUntil(tester, find.text('260'));
    expect(find.text('定价'), findsNothing);
    expect(find.text('兑换'), findsNothing);
    expect(find.text('处理'), findsNothing);
    expect(find.text('确认收到'), findsNothing);

    user.setUser(const User(id: 'user-fixture', nickname: '小满'));
    await _pumpUntil(tester, find.text('确认收到'));
    final receiveButtonRect = tester.getRect(
      find.ancestor(
        of: find.text('确认收到'),
        matching: find.byType(RomanticButton),
      ),
    );
    expect(receiveButtonRect.height, lessThanOrEqualTo(40));
    expect(find.text('定价'), findsOneWidget);
    expect(find.text('兑换'), findsWidgets);
    expect(find.text('处理'), findsOneWidget);
  });

  testWidgets('available gifts use two-column grid on narrow scaled phones', (
    tester,
  ) async {
    fixture.twoAvailableGifts = true;
    await pumpRoute(
      tester,
      '/gift',
      size: const Size(320, 700),
      textScaler: const TextScaler.linear(1.6),
    );
    await _pumpUntil(tester, find.text('礼物商城'));
    await tester.scrollUntilVisible(
      find.text('真实甜品券'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final grid = tester.widget<GridView>(
      find.byKey(const ValueKey('gift-available-grid')),
    );
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('gift list handles unbound, loading, error and pagination', (
    tester,
  ) async {
    await pumpRoute(tester, '/gift', bound: false);
    expect(find.text('还没有绑定另一半'), findsOneWidget);
    expect(find.text('绑定后可一起完成任务赚积分'), findsOneWidget);
    final bindButton = tester.widget<RomanticButton>(
      find.ancestor(
        of: find.text('去绑定'),
        matching: find.byType(RomanticButton),
      ),
    );
    expect(bindButton.variant, RomanticButtonVariant.primary);

    fixture.holdGiftList = true;
    await pumpRoute(tester, '/gift');
    await tester.pump();
    expect(find.text('正在加载礼物'), findsOneWidget);
    fixture.releaseGiftList();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );

    fixture.failGiftList = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('加载失败'));
    expect(find.text('重新加载'), findsOneWidget);

    fixture.failGiftList = false;
    fixture.paginatedGifts = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('礼物第 1 页'));
    await tester.scrollUntilVisible(
      find.text('加载更多'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('加载更多'));
    await _pumpUntil(tester, find.text('礼物第 2 页'));
    expect(fixture.giftPages, containsAll([1, 2]));
  });

  testWidgets(
    'gift load-more error and stale response after refresh are safe',
    (tester) async {
      fixture.paginatedGifts = true;
      fixture.failGiftPage2 = true;
      await pumpRoute(tester, '/gift');
      await _pumpUntil(tester, find.text('礼物第 1 页'));
      await tester.scrollUntilVisible(
        find.text('加载更多'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('加载更多'));
      await _pumpUntil(tester, find.text('加载更多失败'));

      fixture.failGiftPage2 = false;
      fixture.holdGiftPage2 = true;
      await tester.tap(find.text('重试'));
      await _pumpUntilCount(
        tester,
        () => fixture.giftPages.where((p) => p == 2).length,
        2,
      );
      unawaited(
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show(),
      );
      await tester.pump();
      fixture.releaseGiftPage2();
      await tester.pumpAndSettle();
      expect(find.text('礼物第 2 页'), findsNothing);
    },
  );

  testWidgets('list routes and exchange quantity payload work', (tester) async {
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('真实甜品券'));
    router.push('/gift/create');
    await tester.pumpAndSettle();
    expect(find.text('把一个小愿望放进礼物柜'), findsOneWidget);

    router.go('/gift');
    await _pumpUntil(tester, find.text('礼物商城'));
    await tester.scrollUntilVisible(
      find.text('兑换').first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('兑换').first);
    await tester.pump();
    await tester.tap(find.text('兑换').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_rounded).last);
    await tester.tap(find.text('确认兑换').last);
    await _pumpUntilCount(tester, () => fixture.exchangeCalls, 1);
    expect(fixture.lastExchangeBody?['quantity'], 2);
  });

  testWidgets('list confirms pending exchange once and can reject', (
    tester,
  ) async {
    fixture.holdPatch = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('待确认电影券'));
    await tester.tap(find.text('处理'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认兑换'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认').last);
    await tester.tap(find.text('确认').last, warnIfMissed: false);
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths, [endsWith('/confirm')]);
    fixture.releasePatch();
    await tester.pumpAndSettle();

    fixture.patchPaths.clear();
    fixture.holdPatch = false;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('待确认电影券'));
    await tester.tap(find.text('处理'));
    await tester.pumpAndSettle();
    expect(find.text('拒绝兑换'), findsOneWidget);
    await tester.tap(find.text('拒绝兑换'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '暂时不行');
    await tester.tap(find.text('确认拒绝'));
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths.last, endsWith('/cancel'));
    expect(fixture.lastCancelBody?['reason'], '暂时不行');
  });

  testWidgets(
    'create image picker is horizontal and platform selection is safe',
    (tester) async {
      await pumpRoute(tester, '/gift/create');
      final imageCard = find.byKey(const ValueKey('gift-image-card'));
      final imageIcon = find.descendant(
        of: imageCard,
        matching: find.byType(IconWell),
      );
      final title = find.descendant(
        of: imageCard,
        matching: find.text('上传礼物图片'),
      );
      expect(
        tester.getCenter(imageIcon).dx,
        lessThan(tester.getCenter(title).dx),
      );
    },
  );

  testWidgets('list rejection remains available', (tester) async {
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('待确认电影券'));
    await tester.tap(find.text('处理'));
    await tester.pumpAndSettle();
    expect(find.text('拒绝兑换'), findsOneWidget);
    await tester.tap(find.text('拒绝兑换'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '暂时不行');
    await tester.tap(find.text('确认拒绝'));
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths.last, endsWith('/cancel'));
    expect(fixture.lastCancelBody?['reason'], '暂时不行');
  });

  testWidgets('list and records let confirmed recipient mark received', (
    tester,
  ) async {
    fixture.includeConfirmed = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('确认收货券'));
    await tester.tap(find.text('确认收到').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认').last);
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths.last, endsWith('/receive'));

    fixture.patchPaths.clear();
    await pumpRoute(tester, '/gift/exchanges');
    await _pumpUntil(tester, find.text('确认收货券'));
    await tester.tap(find.text('确认收到'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认').last);
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths.last, endsWith('/receive'));
  });

  testWidgets('create form validates and posts all real values once', (
    tester,
  ) async {
    await pumpRoute(tester, '/gift/create');
    expect(find.text('把一个小愿望放进礼物柜'), findsOneWidget);
    expect(
      tester.widget<PageHeader>(find.byType(PageHeader)).eyebrow,
      '把一个小愿望放进礼物柜',
    );
    expect(tester.widget<PageHeader>(find.byType(PageHeader)).title, '添加礼物');
    expect(find.text('上传礼物图片'), findsOneWidget);
    expect(find.byKey(const ValueKey('gift-image-field')), findsNothing);
    expect(find.text('库存数量'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('gift-quantity-add')))
          .label,
      contains('增加库存数量'),
    );
    await tester.ensureVisible(find.text('保存礼物'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存礼物'));
    await tester.pump();
    expect(find.text('请输入礼物名称'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('gift-name-field')),
      '新礼物',
    );
    await tester.enterText(
      find.byKey(const ValueKey('gift-description-field')),
      '一起去体验',
    );
    await tester.tap(find.byKey(const ValueKey('gift-quantity-add')));
    await tester.tap(find.text('保存礼物'));
    await _pumpUntilCount(tester, () => fixture.createCalls, 1);
    await tester.tap(find.text('保存礼物'), warnIfMissed: false);
    expect(fixture.createCalls, 1);
    expect(fixture.lastBody?['name'], '新礼物');
    expect(fixture.lastBody?['description'], '一起去体验');
    expect(fixture.lastBody?['image'], isNull);
    expect(fixture.lastBody?['quantity'], 2);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'image picker uploads before create and passes the returned URL',
    (tester) async {
      final image = File('${Directory.systemTemp.path}/gift-picker-test.png');
      await tester.runAsync(
        () => image.writeAsBytes(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwC'
            'AAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
          ),
        ),
      );
      fixture.pickedImagePath = image.path;
      await pumpRoute(tester, '/gift/create');
      await tester.tap(find.byKey(const ValueKey('gift-image-picker')));
      await tester.pump();
      expect(find.byKey(const ValueKey('gift-image-preview')), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('gift-name-field')),
        '图片礼物',
      );
      await tester.ensureVisible(find.text('保存礼物'));
      await tester.runAsync(() async {
        await tester.tap(find.text('保存礼物'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await _pumpUntilCount(tester, () => fixture.createCalls, 1);
      expect(fixture.uploadCalls, 1);
      expect(fixture.uploadBody, contains('name="file"'));
      expect(fixture.lastBody?['image'], '/uploads/gift.png');

      fixture.pickedImagePath = null;
      await pumpRoute(tester, '/gift/create');
      await tester.tap(find.byKey(const ValueKey('gift-image-picker')));
      await tester.pump();
      expect(find.byKey(const ValueKey('gift-image-preview')), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.runAsync(() => image.delete());
      expect(image.existsSync(), isFalse);
    },
  );

  testWidgets('gift upload parses common string and map responses', (
    tester,
  ) async {
    await pumpRoute(tester, '/gift/create');
    final image = File('${Directory.systemTemp.path}/gift-upload-test.png');
    await tester.runAsync(() => image.writeAsBytes([1, 2, 3]));
    for (final response in [
      '/uploads/string.png',
      {'url': '/uploads/url.png'},
      {'path': '/uploads/path.png'},
      {'image': '/uploads/image.png'},
    ]) {
      fixture.uploadResponse = response;
      final uploaded = await tester.runAsync(
        () => GiftService().uploadImage(image),
      );
      expect(uploaded, contains('/uploads/'));
    }
    expect(fixture.uploadCalls, 4);
    await tester.runAsync(() => image.delete());
  });

  testWidgets('image upload and create share one submit lock', (tester) async {
    final image = File('${Directory.systemTemp.path}/gift-upload-lock.png');
    await tester.runAsync(() => image.writeAsBytes([1, 2, 3]));
    fixture.pickedImagePath = image.path;
    fixture.holdUpload = true;
    await pumpRoute(tester, '/gift/create');
    await tester.tap(find.byKey(const ValueKey('gift-image-picker')));
    await tester.enterText(find.byKey(const ValueKey('gift-name-field')), '礼物');
    await tester.ensureVisible(find.text('保存礼物'));
    await tester.runAsync(() async {
      await tester.tap(find.text('保存礼物'));
      await tester.tap(find.text('保存礼物'), warnIfMissed: false);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await _pumpUntilCount(tester, () => fixture.uploadCalls, 1);
    expect(fixture.uploadCalls, 1);
    expect(fixture.createCalls, 0);
    fixture.releaseUpload();
    await _pumpUntilCount(tester, () => fixture.createCalls, 1);
    await tester.pumpAndSettle();
    await tester.runAsync(() => image.delete());
  });

  testWidgets('upload failure keeps create page open and skips create', (
    tester,
  ) async {
    final image = File('${Directory.systemTemp.path}/gift-upload-fail.png');
    await tester.runAsync(() => image.writeAsBytes([1, 2, 3]));
    fixture.pickedImagePath = image.path;
    fixture.failUpload = true;
    await pumpRoute(tester, '/gift/create');
    await tester.tap(find.byKey(const ValueKey('gift-image-picker')));
    await tester.enterText(find.byKey(const ValueKey('gift-name-field')), '礼物');
    await tester.ensureVisible(find.text('保存礼物'));
    await tester.runAsync(() async {
      await tester.tap(find.text('保存礼物'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await _pumpUntilCount(tester, () => fixture.uploadCalls, 1);
    await tester.pumpAndSettle();
    expect(find.text('添加礼物'), findsWidgets);
    expect(find.textContaining('创建失败'), findsOneWidget);
    expect(fixture.createCalls, 0);
    await tester.runAsync(() => image.delete());
  });

  testWidgets('image picker permission failure is mounted-safe', (
    tester,
  ) async {
    fixture.pickerThrows = true;
    await pumpRoute(tester, '/gift/create');
    await tester.tap(find.byKey(const ValueKey('gift-image-picker')));
    await tester.pump();
    expect(find.textContaining('检查相册权限'), findsOneWidget);
    expect(find.byKey(const ValueKey('gift-image-preview')), findsNothing);
  });

  testWidgets('create survives keyboard narrow layout and disposal', (
    tester,
  ) async {
    fixture.holdCreate = true;
    await pumpRoute(
      tester,
      '/gift/create',
      size: const Size(320, 700),
      textScaler: const TextScaler.linear(1.6),
    );
    await tester.showKeyboard(
      find.byKey(const ValueKey('gift-description-field')),
    );
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byKey(const ValueKey('gift-name-field')), '礼物');
    await tester.ensureVisible(find.text('保存礼物'));
    await tester.tap(find.text('保存礼物'));
    await _pumpUntilCount(tester, () => fixture.createCalls, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    fixture.releaseCreate();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail shows preview hierarchy and role actions', (
    tester,
  ) async {
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('真实甜品券'));
    expect(find.text('兑换价格'), findsOneWidget);
    expect(find.text('你当前有 260 积分'), findsOneWidget);
    expect(find.text('库存'), findsOneWidget);
    expect(find.textContaining('剩余 3 件'), findsOneWidget);
    expect(find.text('待确认兑换'), findsOneWidget);
    expect(find.text('确认'), findsOneWidget);

    fixture.detailCreator = 'user-fixture';
    fixture.noPending = true;
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('立即兑换'));
  });

  testWidgets(
    'gift detail waits for user identity before showing role actions',
    (tester) async {
      fixture.detailCreator = 'partner-fixture';
      fixture.detailPrice = 0;
      fixture.noPending = false;
      fixture.includeConfirmed = true;
      final user = _UserNotifier(null);
      await pumpRoute(tester, '/gift/gift-fixture', user: user);
      await _pumpUntil(tester, find.text('真实甜品券'));
      expect(find.text('为这个礼物定价'), findsNothing);
      expect(find.text('立即兑换'), findsNothing);
      expect(find.text('拒绝'), findsNothing);
      expect(find.text('确认'), findsNothing);
      expect(find.text('确认收到'), findsNothing);

      user.setUser(const User(id: 'user-fixture', nickname: '小满'));
      await _pumpUntil(tester, find.text('确认收到'));
      expect(find.text('为这个礼物定价'), findsOneWidget);
      expect(find.text('拒绝'), findsOneWidget);
      expect(find.text('确认'), findsOneWidget);
    },
  );

  testWidgets(
    'detail confirmed recipient can receive and configured image URL is used',
    (tester) async {
      fixture.includeConfirmed = true;
      fixture.noPending = true;
      await pumpRoute(tester, '/gift/gift-fixture');
      await _pumpUntil(tester, find.text('确认收到'));
      final image = tester.widget<Image>(
        find.byKey(const ValueKey('gift-detail-image')),
      );
      expect(
        (image.image as NetworkImage).url,
        'http://localhost:3000/images/gift.png',
      );
      await tester.ensureVisible(find.text('确认收到'));
      await tester.pump();
      await tester.tap(find.text('确认收到'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('确认').last);
      await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
      expect(fixture.patchPaths.last, endsWith('/receive'));
    },
  );

  testWidgets('detail price, exchange, confirm and reject payloads work', (
    tester,
  ) async {
    fixture.detailCreator = 'partner-fixture';
    fixture.detailPrice = 0;
    fixture.noPending = true;
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('为这个礼物定价'));
    await tester.tap(find.text('为这个礼物定价'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认定价'));
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths.last, '/gift/gift-fixture/price');
    expect(fixture.lastPriceBody?['pointsCost'], 50);

    fixture.patchPaths.clear();
    fixture.detailPrice = 80;
    fixture.detailCreator = 'partner-fixture';
    fixture.noPending = false;
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('拒绝'));
    await tester.ensureVisible(find.text('拒绝'));
    await tester.tap(find.text('拒绝'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '库存不足');
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text('确认拒绝'));
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths.last, endsWith('/cancel'));
    expect(fixture.lastCancelBody?['reason'], '库存不足');
  });

  testWidgets('detail exchange uses balance, quantity and duplicate lock', (
    tester,
  ) async {
    fixture.detailCreator = 'user-fixture';
    fixture.noPending = true;
    fixture.holdExchange = true;
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('立即兑换'));
    expect(fixture.balanceCalls, greaterThan(0));
    await tester.tap(find.text('立即兑换'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认').last);
    await tester.tap(find.text('确认').last, warnIfMissed: false);
    await _pumpUntilCount(tester, () => fixture.exchangeCalls, 1);
    expect(fixture.exchangeCalls, 1);
    expect(fixture.lastExchangeBody?['quantity'], 1);
    fixture.releaseExchange();
    await tester.pumpAndSettle();
  });

  testWidgets('detail confirms pending exchange once', (tester) async {
    fixture.detailCreator = 'partner-fixture';
    fixture.holdPatch = true;
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('拒绝'));
    await tester.ensureVisible(find.text('确认'));
    await tester.tap(find.text('确认'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认').last);
    await tester.tap(find.text('确认').last, warnIfMissed: false);
    await _pumpUntilCount(tester, () => fixture.patchPaths.length, 1);
    expect(fixture.patchPaths, [endsWith('/confirm')]);
    fixture.releasePatch();
    await tester.pumpAndSettle();
  });

  testWidgets('records filter refresh pagination and local time work', (
    tester,
  ) async {
    fixture.paginatedExchanges = true;
    await pumpRoute(tester, '/gift/exchanges');
    await _pumpUntil(tester, find.text('兑换第 1 页'));
    expect(find.text('每一次兑换都保留一条小记录'), findsOneWidget);
    expect(
      tester.widget<PageHeader>(find.byType(PageHeader)).eyebrow,
      '每一次兑换都保留一条小记录',
    );
    expect(tester.widget<PageHeader>(find.byType(PageHeader)).title, '兑换记录');
    expect(find.text('全部'), findsOneWidget);
    expect(find.text('待确认'), findsWidgets);
    expect(find.text('已完成'), findsWidgets);
    await tester.tap(find.text('待确认').first);
    expect(find.text('已完成兑换'), findsNothing);
    await tester.tap(find.text('全部'));
    await tester.scrollUntilVisible(
      find.text('加载更多'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('加载更多'));
    await _pumpUntilCount(tester, () => fixture.myExchangeCalls, 2);
    final before = fixture.myExchangeCalls;
    unawaited(
      tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show(),
    );
    await tester.pump();
    await tester.pump();
    await _pumpUntilCount(tester, () => fixture.myExchangeCalls, before + 1);
  });

  testWidgets('records filter finds matching record on a later page', (
    tester,
  ) async {
    fixture.paginatedExchanges = true;
    fixture.noPending = true;
    fixture.pendingOnSecondPage = true;
    await pumpRoute(tester, '/gift/exchanges');
    await _pumpUntil(tester, find.text('兑换第 1 页'));
    await tester.tap(find.text('待确认').first);
    await _pumpUntil(tester, find.text('后页待确认'));
    expect(fixture.myExchangeCalls, greaterThanOrEqualTo(2));
  });

  testWidgets(
    'records load-more error and stale response after refresh are safe',
    (tester) async {
      fixture.paginatedExchanges = true;
      fixture.failMyExchangePage2 = true;
      await pumpRoute(tester, '/gift/exchanges');
      await _pumpUntil(tester, find.text('兑换第 1 页'));
      await tester.scrollUntilVisible(
        find.text('加载更多'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('加载更多'));
      await _pumpUntil(tester, find.text('加载更多失败'));

      fixture.failMyExchangePage2 = false;
      fixture.holdMyExchangePage2 = true;
      await tester.tap(find.text('重试'));
      await _pumpUntilCount(tester, () => fixture.myPage2Calls, 2);
      await tester.drag(
        find.byKey(const ValueKey('exchange-records-scroll')),
        const Offset(0, 500),
      );
      await tester.pump();
      fixture.releaseMyExchangePage2();
      await tester.pumpAndSettle();
      expect(find.text('兑换第 2 页'), findsNothing);
    },
  );

  testWidgets('auxiliary exchange failure preserves gift list and detail', (
    tester,
  ) async {
    fixture.failExchangeRequests = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('真实甜品券'));
    expect(find.text('待处理兑换暂时无法加载'), findsOneWidget);

    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('真实甜品券'));
    expect(find.text('待处理兑换暂时无法加载'), findsOneWidget);
  });

  testWidgets('list and detail expose all actionable exchanges across pages', (
    tester,
  ) async {
    fixture.multiPageActions = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('后页待确认 A'));
    expect(find.text('后页待确认 B'), findsOneWidget);
    expect(fixture.myExchangePages, containsAll([1, 2, 3, 4]));

    fixture.myExchangePages.clear();
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.textContaining('TA 提交了'));
    expect(fixture.myExchangePages, containsAll([1, 2, 3, 4]));
    expect(find.textContaining('TA 提交了'), findsNWidgets(2));
  });

  testWidgets('balance failure is explicit and recovery enables exchange', (
    tester,
  ) async {
    fixture.failBalance = true;
    fixture.noPending = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('真实甜品券'));
    expect(find.text('积分余额暂时无法加载'), findsOneWidget);
    final exchange = tester.widget<RomanticButton>(
      find.ancestor(
        of: find.text('兑换').first,
        matching: find.byType(RomanticButton),
      ),
    );
    expect(exchange.onPressed, isNull);

    fixture.failBalance = false;
    await tester.tap(find.text('重试').first);
    await _pumpUntil(tester, find.text('260'));
    fixture.failBalance = true;
    unawaited(
      tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show(),
    );
    await _pumpUntil(tester, find.text('积分余额暂时无法加载'));
    expect(find.text('真实甜品券'), findsWidgets);
    fixture.failBalance = false;
    await tester.tap(find.text('重试').first);
    await _pumpUntilCount(tester, () => fixture.balanceCalls, 4);

    fixture.failBalance = true;
    fixture.detailCreator = 'user-fixture';
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('真实甜品券'));
    expect(find.text('积分余额暂时无法加载'), findsOneWidget);
    expect(find.text('立即兑换'), findsNothing);
    fixture.failBalance = false;
    await tester.tap(find.text('重试').first);
    await _pumpUntil(tester, find.text('立即兑换'));
  });

  testWidgets('list balance retries coalesce and latest refresh wins', (
    tester,
  ) async {
    fixture.failBalance = true;
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('积分余额暂时无法加载'));
    await tester.pumpAndSettle();
    fixture.failBalance = false;
    fixture.heldBalanceCalls.add(2);
    fixture.balanceValues[2] = 111;
    await tester.ensureVisible(find.text('重试').first);
    await tester.pump();
    await tester.tap(find.text('重试').first);
    await tester.tap(find.text('重试').first, warnIfMissed: false);
    await tester.pump();
    await _pumpUntilCount(tester, () => fixture.balanceCalls, 2);
    expect(fixture.balanceCalls, 2);

    fixture.balanceValues[3] = 333;
    unawaited(
      tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show(),
    );
    await _pumpUntilCount(tester, () => fixture.balanceCalls, 3);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pump();
    await _pumpUntil(tester, find.text('333'));
    fixture.releaseBalance(2);
    await tester.pumpAndSettle();
    expect(find.text('333'), findsOneWidget);
    expect(find.text('111'), findsNothing);
  });

  testWidgets('detail balance retries coalesce and latest refresh wins', (
    tester,
  ) async {
    fixture.failBalance = true;
    fixture.detailCreator = 'user-fixture';
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('积分余额暂时无法加载'));
    await tester.pumpAndSettle();
    fixture.failBalance = false;
    fixture.heldBalanceCalls.add(2);
    fixture.balanceValues[2] = 111;
    await tester.ensureVisible(find.text('重试').first);
    await tester.pump();
    await tester.tap(find.text('重试').first);
    await tester.tap(find.text('重试').first, warnIfMissed: false);
    await tester.pump();
    await _pumpUntilCount(tester, () => fixture.balanceCalls, 2);
    expect(fixture.balanceCalls, 2);

    fixture.balanceValues[3] = 444;
    unawaited(
      tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show(),
    );
    await _pumpUntilCount(tester, () => fixture.balanceCalls, 3);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pump();
    await _pumpUntil(tester, find.textContaining('444'));
    fixture.releaseBalance(2);
    await tester.pumpAndSettle();
    expect(find.textContaining('444'), findsOneWidget);
    expect(find.textContaining('111'), findsNothing);
  });

  testWidgets('refresh failure preserves stale list and records with retry', (
    tester,
  ) async {
    await pumpRoute(tester, '/gift');
    await _pumpUntil(tester, find.text('真实甜品券'));
    fixture.failGiftList = true;
    await tester.drag(
      find.byKey(const ValueKey('gift-list-scroll')),
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();
    expect(find.text('真实甜品券'), findsWidgets);
    expect(find.text('礼物列表暂时无法加载'), findsOneWidget);

    fixture.failGiftList = false;
    await pumpRoute(tester, '/gift/exchanges');
    await _pumpUntil(tester, find.text('兑换第 1 页'));
    fixture.failMyExchangeRequests = true;
    await tester.drag(
      find.byKey(const ValueKey('exchange-records-scroll')),
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();
    expect(find.text('兑换第 1 页'), findsOneWidget);
    expect(find.text('兑换记录暂时无法加载'), findsOneWidget);
  });

  testWidgets('records map confirmed and cancelled statuses', (tester) async {
    fixture.noPending = true;
    fixture.mappingStatus = 'confirmed';
    await pumpRoute(tester, '/gift/exchanges');
    await _pumpUntil(tester, find.text('已确认'));

    fixture.mappingStatus = 'cancelled';
    await pumpRoute(tester, '/gift/exchanges');
    await _pumpUntil(tester, find.textContaining('已取消'));
    expect(find.textContaining('已取消'), findsOneWidget);
  });

  testWidgets('detail loading error overlap and disposal are safe', (
    tester,
  ) async {
    fixture.holdDetail = true;
    await pumpRoute(tester, '/gift/gift-fixture');
    expect(find.text('正在加载礼物详情'), findsOneWidget);
    router.go('/gift');
    fixture.releaseDetail();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    fixture.failDetail = true;
    await pumpRoute(tester, '/gift/gift-fixture');
    await _pumpUntil(tester, find.text('加载失败'));
    expect(find.text('重新加载'), findsOneWidget);
  });

  testWidgets('detail and records tolerate immediate dispose', (tester) async {
    await pumpRoute(tester, '/gift/gift-fixture');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await pumpRoute(tester, '/gift/exchanges');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'gift list immediate dispose and deferred route return are safe',
    (tester) async {
      await pumpRoute(tester, '/gift');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await pumpRoute(tester, '/gift');
      await _pumpUntil(tester, find.byKey(const ValueKey('gift-create-fab')));
      await tester.tap(find.byKey(const ValueKey('gift-create-fab')));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 25));
  }
  expect(finder, findsWidgets);
}

Future<void> _pumpUntilCount(
  WidgetTester tester,
  int Function() value,
  int expected,
) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  for (var i = 0; i < 100 && value() < expected; i++) {
    await tester.pump(const Duration(milliseconds: 25));
  }
  expect(value(), greaterThanOrEqualTo(expected));
}

class _GiftHttpOverrides extends HttpOverrides {
  bool holdGiftList = false;
  bool failGiftList = false;
  bool failGiftPage2 = false;
  bool holdGiftPage2 = false;
  bool paginatedGifts = false;
  bool holdCreate = false;
  bool holdUpload = false;
  bool failUpload = false;
  bool holdPatch = false;
  bool holdExchange = false;
  bool holdDetail = false;
  bool failDetail = false;
  bool failExchangeRequests = false;
  bool failMyExchangeRequests = false;
  bool failMyExchangePage2 = false;
  bool holdMyExchangePage2 = false;
  bool pendingOnSecondPage = false;
  bool pickerThrows = false;
  bool failBalance = false;
  bool multiPageActions = false;
  bool noPending = false;
  bool paginatedExchanges = false;
  bool includeConfirmed = false;
  String? mappingStatus;
  bool twoAvailableGifts = false;
  String? pickedImagePath;
  String detailCreator = 'partner-fixture';
  int detailPrice = 80;
  int createCalls = 0;
  int uploadCalls = 0;
  int exchangeCalls = 0;
  int balanceCalls = 0;
  int myExchangeCalls = 0;
  int myPage2Calls = 0;
  final giftPages = <int>[];
  final myExchangePages = <int>[];
  final heldBalanceCalls = <int>{};
  final balanceValues = <int, int>{};
  final patchPaths = <String>[];
  Map<String, dynamic>? lastBody;
  Map<String, dynamic>? lastPriceBody;
  Map<String, dynamic>? lastCancelBody;
  Map<String, dynamic>? lastExchangeBody;
  String uploadBody = '';
  dynamic uploadResponse = const {'url': '/uploads/gift.png'};
  Completer<void>? _giftGate;
  Completer<void>? _giftPage2Gate;
  Completer<void>? _createGate;
  Completer<void>? _uploadGate;
  Completer<void>? _patchGate;
  Completer<void>? _exchangeGate;
  Completer<void>? _detailGate;
  Completer<void>? _myExchangePage2Gate;
  final _balanceGates = <int, Completer<void>>{};

  void reset() {
    holdGiftList = false;
    failGiftList = false;
    failGiftPage2 = false;
    holdGiftPage2 = false;
    paginatedGifts = false;
    holdCreate = false;
    holdUpload = false;
    failUpload = false;
    holdPatch = false;
    holdExchange = false;
    holdDetail = false;
    failDetail = false;
    failExchangeRequests = false;
    failMyExchangeRequests = false;
    failMyExchangePage2 = false;
    holdMyExchangePage2 = false;
    pendingOnSecondPage = false;
    pickerThrows = false;
    failBalance = false;
    multiPageActions = false;
    noPending = false;
    paginatedExchanges = false;
    includeConfirmed = false;
    mappingStatus = null;
    twoAvailableGifts = false;
    pickedImagePath = null;
    detailCreator = 'partner-fixture';
    detailPrice = 80;
    createCalls = 0;
    uploadCalls = 0;
    exchangeCalls = 0;
    balanceCalls = 0;
    myExchangeCalls = 0;
    myPage2Calls = 0;
    giftPages.clear();
    myExchangePages.clear();
    heldBalanceCalls.clear();
    balanceValues.clear();
    patchPaths.clear();
    lastBody = null;
    lastPriceBody = null;
    lastCancelBody = null;
    lastExchangeBody = null;
    uploadBody = '';
    uploadResponse = const {'url': '/uploads/gift.png'};
    _giftGate = null;
    _giftPage2Gate = null;
    _createGate = null;
    _uploadGate = null;
    _patchGate = null;
    _exchangeGate = null;
    _detailGate = null;
    _myExchangePage2Gate = null;
    _balanceGates.clear();
  }

  void releaseGiftList() {
    holdGiftList = false;
    _giftGate?.complete();
  }

  void releaseGiftPage2() {
    holdGiftPage2 = false;
    _giftPage2Gate?.complete();
  }

  void releaseCreate() {
    holdCreate = false;
    _createGate?.complete();
  }

  void releaseUpload() {
    holdUpload = false;
    _uploadGate?.complete();
  }

  void releasePatch() {
    holdPatch = false;
    _patchGate?.complete();
  }

  void releaseExchange() {
    holdExchange = false;
    _exchangeGate?.complete();
  }

  void releaseDetail() {
    holdDetail = false;
    _detailGate?.complete();
  }

  void releaseMyExchangePage2() {
    holdMyExchangePage2 = false;
    _myExchangePage2Gate?.complete();
  }

  void releaseBalance(int call) {
    heldBalanceCalls.remove(call);
    _balanceGates[call]?.complete();
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _GiftHttpClient(this);

  Future<_ResponseData> respond(String method, Uri uri, List<int> body) async {
    if (uri.path == '/upload' && method == 'POST') {
      uploadCalls++;
      uploadBody = utf8.decode(body, allowMalformed: true);
      if (holdUpload) {
        _uploadGate ??= Completer<void>();
        await _uploadGate!.future;
      }
      if (failUpload) return _error('上传失败');
      return _ok(uploadResponse);
    }
    lastBody = body.isEmpty
        ? null
        : jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
    final page = int.tryParse(uri.queryParameters['page'] ?? '1') ?? 1;
    if (uri.path == '/points/balance') {
      balanceCalls++;
      final call = balanceCalls;
      if (heldBalanceCalls.contains(call)) {
        _balanceGates[call] ??= Completer<void>();
        await _balanceGates[call]!.future;
      }
      if (failBalance) return _error('余额失败');
      return _ok({
        'balance': balanceValues[call] ?? 260,
        'totalEarned': 500,
        'totalSpent': 240,
      });
    }
    if (uri.path == '/gift' && method == 'GET') {
      giftPages.add(page);
      if (page == 2 && holdGiftPage2) {
        _giftPage2Gate ??= Completer<void>();
        await _giftPage2Gate!.future;
      }
      if (page == 2 && failGiftPage2) return _error('加载更多失败');
      if (holdGiftList) {
        _giftGate ??= Completer<void>();
        await _giftGate!.future;
      }
      if (failGiftList) return _error('礼物列表失败');
      return _ok({
        'list': paginatedGifts
            ? [gift('gift-$page', '礼物第 $page 页')]
            : [
                gift('gift-fixture', '真实甜品券'),
                if (twoAvailableGifts) gift('gift-second', '第二个礼物'),
                gift('unpriced', '待定价礼物', creator: 'partner-fixture', price: 0),
              ],
        'total': paginatedGifts ? 2 : 2,
        'page': page,
        'pageSize': paginatedGifts ? 1 : 20,
      });
    }
    if (uri.path == '/gift' && method == 'POST') {
      createCalls++;
      if (holdCreate) {
        _createGate ??= Completer<void>();
        await _createGate!.future;
      }
      return _ok(gift('created', lastBody?['name'] as String? ?? '新礼物'));
    }
    if (uri.path == '/gift/gift-fixture' && method == 'GET') {
      if (holdDetail) {
        _detailGate ??= Completer<void>();
        await _detailGate!.future;
      }
      if (failDetail) return _error('详情失败');
      return _ok(
        gift(
          'gift-fixture',
          '真实甜品券',
          creator: detailCreator,
          price: detailPrice,
        ),
      );
    }
    if (uri.path == '/gift/exchanges/my' && method == 'GET') {
      myExchangeCalls++;
      myExchangePages.add(page);
      if (page == 2) {
        myPage2Calls++;
        if (holdMyExchangePage2) {
          _myExchangePage2Gate ??= Completer<void>();
          await _myExchangePage2Gate!.future;
        }
        if (failMyExchangePage2) return _error('加载更多失败');
      }
      if (failExchangeRequests || failMyExchangeRequests) {
        return _error('兑换记录失败');
      }
      return _ok(_exchangePage(page, mine: true));
    }
    if (uri.path == '/gift/exchanges/gift' && method == 'GET') {
      if (failExchangeRequests) return _error('兑换记录失败');
      return _ok(_exchangePage(page, mine: false));
    }
    if (uri.path == '/gift/gift-fixture/exchange' && method == 'POST') {
      exchangeCalls++;
      lastExchangeBody = lastBody;
      if (holdExchange) {
        _exchangeGate ??= Completer<void>();
        await _exchangeGate!.future;
      }
      return _ok(exchange('new-exchange', user: 'user-fixture'));
    }
    if (method == 'PATCH') {
      patchPaths.add(uri.path);
      if (holdPatch) {
        _patchGate ??= Completer<void>();
        await _patchGate!.future;
      }
      if (uri.path.endsWith('/price')) {
        lastPriceBody = lastBody;
        return _ok(gift('gift-fixture', '真实甜品券'));
      }
      if (uri.path.endsWith('/cancel')) {
        lastCancelBody = lastBody;
      }
      return _ok(exchange('pending-exchange', user: 'partner-fixture'));
    }
    return _ok(null);
  }

  Map<String, dynamic> _exchangePage(int page, {required bool mine}) {
    final items = <Map<String, dynamic>>[];
    if (multiPageActions) {
      if (page == 2 && mine) {
        items.add(
          exchange('later-action-a', user: 'partner-fixture', name: '后页待确认 A'),
        );
      }
      if (page == 4 && mine) {
        items.add(
          exchange('later-action-b', user: 'partner-fixture', name: '后页待确认 B'),
        );
      }
      return {'list': items, 'total': 4, 'page': page, 'pageSize': 1};
    }
    if (!noPending && page == 1) {
      items.add(
        exchange(
          'pending-exchange',
          user: mine ? 'user-fixture' : 'partner-fixture',
          name: '待确认电影券',
        ),
      );
    }
    if (pendingOnSecondPage && mine && page == 2) {
      items.add(exchange('later-pending', user: 'user-fixture', name: '后页待确认'));
    }
    if (includeConfirmed && mine && page == 1) {
      items.add(
        exchange(
          'confirmed-exchange',
          user: 'user-fixture',
          name: '确认收货券',
          status: 'confirmed',
        ),
      );
    }
    if (mappingStatus != null && mine && page == 1) {
      items.add(
        exchange(
          'mapping-$mappingStatus',
          user: 'user-fixture',
          name: '状态映射礼物',
          status: mappingStatus!,
        ),
      );
    }
    items.add(
      exchange(
        'record-$mine-$page',
        user: 'user-fixture',
        name: page == 1 ? '兑换第 1 页' : '兑换第 2 页',
        status: 'completed',
      ),
    );
    return {
      'list': items,
      'total': paginatedExchanges ? 4 : items.length,
      'page': page,
      'pageSize': paginatedExchanges ? 2 : 20,
    };
  }

  Map<String, dynamic> gift(
    String id,
    String name, {
    String creator = 'user-fixture',
    int price = 80,
  }) => {
    'id': id,
    'coupleId': 'couple-fixture',
    'creatorId': creator,
    'name': name,
    'description': '兑换后一起去体验',
    'image': '/images/gift.png',
    'pointsCost': price,
    'quantity': 5,
    'remainingQuantity': 3,
    'isActive': true,
    'createdAt': '2026-06-14T10:42:00.000Z',
    'updatedAt': '2026-06-14T10:42:00.000Z',
  };

  Map<String, dynamic> exchange(
    String id, {
    required String user,
    String name = '待确认电影券',
    String status = 'pending',
  }) => {
    'id': id,
    'coupleId': 'couple-fixture',
    'userId': user,
    'giftId': 'gift-fixture',
    'giftName': name,
    'pointsCost': 80,
    'quantity': 1,
    'status': status,
    'createdAt': '2026-06-14T10:42:00.000Z',
    'updatedAt': '2026-06-14T10:42:00.000Z',
  };

  _ResponseData _ok(dynamic data) =>
      _ResponseData(200, {'code': 0, 'data': data});
  _ResponseData _error(String message) =>
      _ResponseData(200, {'code': 500, 'message': message, 'data': null});
}

class _ResponseData {
  final int statusCode;
  final dynamic data;
  const _ResponseData(this.statusCode, this.data);
}

class _GiftHttpClient implements HttpClient {
  final _GiftHttpOverrides fixture;
  _GiftHttpClient(this.fixture);
  @override
  Duration idleTimeout = const Duration(seconds: 3);
  @override
  Duration? connectionTimeout;
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _GiftHttpRequest(fixture, method, url);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);
  @override
  void close({bool force = false}) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GiftHttpRequest implements HttpClientRequest {
  final _GiftHttpOverrides fixture;
  @override
  final String method;
  @override
  final Uri uri;
  final _body = <int>[];
  _GiftHttpRequest(this.fixture, this.method, this.uri);
  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  bool persistentConnection = true;
  @override
  final HttpHeaders headers = _GiftHeaders();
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
      _GiftHttpResponse(await fixture.respond(method, uri, _body));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GiftHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  final _ResponseData response;
  late final List<int> bytes = utf8.encode(jsonEncode(response.data));
  _GiftHttpResponse(this.response);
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
  final HttpHeaders headers = _GiftHeaders();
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

class _GiftHeaders implements HttpHeaders {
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
