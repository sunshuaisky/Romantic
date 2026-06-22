import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:romantic_app/theme/app_colors.dart';
import 'package:romantic_app/theme/app_theme.dart';
import 'package:romantic_app/widgets/app_page.dart';
import 'package:romantic_app/widgets/content_state.dart';
import 'package:romantic_app/widgets/empty_state.dart';
import 'package:romantic_app/widgets/icon_well.dart';
import 'package:romantic_app/widgets/page_background.dart';
import 'package:romantic_app/widgets/page_header.dart';
import 'package:romantic_app/widgets/romantic_button.dart';
import 'package:romantic_app/widgets/romantic_card.dart';
import 'package:romantic_app/widgets/status_badge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('preview color tokens and warm Material theme form the contract', () {
    final theme = AppTheme.light;

    expect(AppColors.cream0, const Color(0xFFFFFDF9));
    expect(AppColors.cream1, const Color(0xFFFFF8EF));
    expect(AppColors.cream2, const Color(0xFFFFEFD9));
    expect(AppColors.card, const Color(0xFFFFFEFA));
    expect(AppColors.line, const Color(0xFFEFD6C8));
    expect(AppColors.text, const Color(0xFF613C42));
    expect(AppColors.strawberry, const Color(0xFFE95572));
    expect(AppColors.strawberryDeep, const Color(0xFFC93455));
    expect(AppColors.honey, const Color(0xFFF5B84B));
    expect(AppColors.mint, const Color(0xFF72C9AD));
    expect(AppColors.sky, const Color(0xFF79B8F2));
    expect(AppColors.lavender, const Color(0xFFB69BE8));
    expect(theme.colorScheme.primary, AppColors.strawberry);
    expect(theme.scaffoldBackgroundColor, AppColors.cream0);

    final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
    expect(cardShape.borderRadius, BorderRadius.circular(30));

    final buttonShape =
        theme.elevatedButtonTheme.style!.shape!.resolve({})!
            as RoundedRectangleBorder;
    expect(buttonShape.borderRadius, BorderRadius.circular(24));
  });

  testWidgets('shared components match preview colors and elevation', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        Column(
          children: [
            const RomanticCard(child: Text('卡片')),
            RomanticButton.primary(label: '主按钮', onPressed: () {}),
            const IconWell(icon: Icons.favorite_rounded, semanticLabel: '默认图标'),
          ],
        ),
      ),
    );

    final card = tester.widget<Container>(
      find.byKey(const ValueKey('romantic-card')),
    );
    final cardDecoration = card.decoration! as BoxDecoration;
    expect(cardDecoration.color, AppColors.card);
    expect(cardDecoration.borderRadius, BorderRadius.circular(30));
    expect(cardDecoration.border, Border.all(color: AppColors.line));
    expect(cardDecoration.boxShadow, AppColors.softShadowMd);

    final buttonInk = tester.widget<Ink>(
      find.byKey(const ValueKey('romantic-button')),
    );
    final buttonDecoration = buttonInk.decoration! as BoxDecoration;
    expect(buttonDecoration.gradient, AppColors.primaryGradient);
    expect(buttonDecoration.border!.top.color, Colors.transparent);

    final icon = tester.widget<Container>(
      find.byKey(const ValueKey('icon-well')),
    );
    final iconDecoration = icon.decoration! as BoxDecoration;
    expect(iconDecoration.color, AppColors.strawberrySoft);
    final iconWidget = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('icon-well')),
        matching: find.byType(Icon),
      ),
    );
    expect(iconWidget.color, AppColors.strawberry);
  });

  test(
    'theme and semantic foregrounds meet the accessible contrast contract',
    () {
      final theme = AppTheme.light;
      final elevatedStyle = theme.elevatedButtonTheme.style!;
      final filledStyle = theme.filledButtonTheme.style!;

      expect(AppColors.honeyDeep, const Color(0xFF855A08));
      expect(AppColors.mintDeep, const Color(0xFF2F755F));
      expect(AppColors.skyDeep, const Color(0xFF3D74A7));
      expect(AppColors.dangerDeep, const Color(0xFFA6273A));
      expect(AppColors.accent, AppColors.honeyDeep);
      expect(AppColors.accentGold, AppColors.honeyDeep);
      expect(AppColors.warning, AppColors.honeyDeep);
      expect(AppColors.success, AppColors.mintDeep);
      expect(AppColors.info, AppColors.skyDeep);

      _expectAccessibleContrast(
        elevatedStyle.foregroundColor!.resolve({})!,
        elevatedStyle.backgroundColor!.resolve({})!,
      );
      _expectAccessibleContrast(
        filledStyle.foregroundColor!.resolve({})!,
        filledStyle.backgroundColor!.resolve({})!,
      );
      _expectAccessibleContrast(
        theme.floatingActionButtonTheme.foregroundColor!,
        theme.floatingActionButtonTheme.backgroundColor!,
      );
      _expectPreviewContrast(
        theme.colorScheme.onPrimary,
        theme.colorScheme.primary,
      );
      expect(theme.colorScheme.error, AppColors.dangerDeep);
      expect(theme.colorScheme.onError, AppColors.cream0);
      _expectAccessibleContrast(
        theme.colorScheme.onError,
        theme.colorScheme.error,
      );
      expect(AppColors.textHint, AppColors.soft);
      _expectAccessibleContrast(AppColors.textHint, AppColors.cream0);
      _expectAccessibleContrast(AppColors.textHint, AppColors.cream1);
      _expectAccessibleContrast(
        theme.textTheme.bodySmall!.color!,
        AppColors.cream1,
      );
      _expectAccessibleContrast(
        theme.inputDecorationTheme.hintStyle!.color!,
        AppColors.cream1,
      );
    },
  );

  testWidgets('shared design-system widgets render at 390x844', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        PageBackground(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              RomanticCard(child: Text('纸面卡片')),
              StatusBadge(text: '待确认'),
              EmptyState(
                icon: Icons.card_giftcard_rounded,
                title: '还没有礼物',
                subtitle: '用一个小愿望开始吧',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('page-background')), findsOneWidget);
    expect(find.byKey(const ValueKey('page-background-blobs')), findsOneWidget);
    expect(find.byKey(const ValueKey('romantic-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('status-badge')), findsOneWidget);
    expect(find.byKey(const ValueKey('empty-state')), findsOneWidget);
    expect(find.text('纸面卡片'), findsOneWidget);
    expect(find.text('待确认'), findsOneWidget);
    expect(find.text('还没有礼物'), findsOneWidget);
    expect(find.text('用一个小愿望开始吧'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty state respects reduced motion and invokes its action', (
    tester,
  ) async {
    var actionCount = 0;

    await tester.pumpWidget(
      _testApp(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: EmptyState(
            icon: Icons.refresh_rounded,
            title: '加载失败',
            subtitle: '请稍后再试',
            action: FilledButton(
              onPressed: () => actionCount++,
              child: const Text('再试一次'),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('empty-state')), findsOneWidget);
    expect(find.byKey(const ValueKey('empty-state-icon')), findsOneWidget);
    expect(find.text('加载失败'), findsOneWidget);
    expect(find.text('请稍后再试'), findsOneWidget);
    expect(find.text('再试一次'), findsOneWidget);

    await tester.tap(find.text('再试一次'));
    await tester.pumpAndSettle();

    expect(actionCount, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty state uses the preview dashed rounded border', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        const EmptyState(icon: Icons.card_giftcard_rounded, title: '还没有礼物'),
      ),
    );

    expect(
      find.byKey(const ValueKey('empty-state-dashed-border')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('empty-state-dashed-border')),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets('task badges distinguish waiting confirmation and completed', (
    tester,
  ) async {
    await _expectBadge(
      tester,
      StatusBadge.taskStatus('completed'),
      label: '待确认',
      background: AppColors.skySoft,
      foreground: AppColors.skyDeep,
    );
    await _expectBadge(
      tester,
      StatusBadge.taskStatus('confirmed'),
      label: '已完成',
      background: AppColors.mintSoft,
      foreground: AppColors.mintDeep,
    );
  });

  testWidgets(
    'exchange badges match pending completed and cancelled previews',
    (tester) async {
      await _expectBadge(
        tester,
        StatusBadge.exchangeStatus('pending'),
        label: '待确认',
        background: AppColors.skySoft,
        foreground: AppColors.skyDeep,
      );
      await _expectBadge(
        tester,
        StatusBadge.exchangeStatus('completed'),
        label: '已完成',
        background: AppColors.mintSoft,
        foreground: AppColors.mintDeep,
      );
      await _expectBadge(
        tester,
        StatusBadge.exchangeStatus('cancelled'),
        label: '取消',
        background: AppColors.dangerSoft,
        foreground: AppColors.dangerDeep,
      );
    },
  );

  testWidgets('every status badge pair meets accessible contrast', (
    tester,
  ) async {
    const taskStatuses = [
      'pending',
      'accepted',
      'in_progress',
      'completed',
      'confirmed',
      'rejected',
      'cancelled',
      'unknown',
    ];
    const exchangeStatuses = [
      'pending',
      'confirmed',
      'completed',
      'cancelled',
      'unknown',
    ];

    for (final status in taskStatuses) {
      await _expectBadgeContrast(tester, StatusBadge.taskStatus(status));
    }
    for (final status in exchangeStatuses) {
      await _expectBadgeContrast(tester, StatusBadge.exchangeStatus(status));
    }
    await _expectBadgeContrast(tester, const StatusBadge(text: '默认标签'));
  });

  testWidgets('shared widgets render on narrow phones with scaled text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: PageBackground(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: const [
                RomanticCard(child: Text('一段需要在窄屏和大字号下正常换行的卡片文字')),
                EmptyState(
                  icon: Icons.card_giftcard_rounded,
                  title: '还没有可以兑换的礼物',
                  subtitle: '用一个小愿望开始，并等待对方确认',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('AppPage scrolls on a small phone and invokes refresh', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var refreshCount = 0;

    await tester.pumpWidget(
      _testApp(
        AppPage(
          shellBottomPadding: 88,
          onRefresh: () async => refreshCount++,
          child: Column(
            children: List.generate(
              12,
              (index) => SizedBox(
                height: 80,
                child: Text(index == 11 ? '最后一项' : '内容 $index'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('app-page-scroll-view')), findsOneWidget);
    expect(find.text('最后一项').hitTestable(), findsNothing);
    await tester.drag(
      find.byKey(const ValueKey('app-page-scroll-view')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(find.text('最后一项').hitTestable(), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('app-page-scroll-view')),
      const Offset(0, 700),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('app-page-scroll-view')),
      const Offset(0, 220),
    );
    await tester.pumpAndSettle();
    expect(refreshCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'AppPage applies safe area, app bar, centered width, and shell padding',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _testApp(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(800, 900),
              padding: EdgeInsets.only(top: 32, bottom: 20),
            ),
            child: AppPage(
              appBar: AppBar(title: const Text('详情')),
              maxContentWidth: 360,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
              shellBottomPadding: 72,
              child: const SizedBox(
                key: ValueKey('app-page-content'),
                height: 100,
              ),
            ),
          ),
        ),
      );

      expect(find.text('详情'), findsOneWidget);
      final scrollView = tester.widget<SingleChildScrollView>(
        find.byKey(const ValueKey('app-page-scroll-view')),
      );
      expect(scrollView.padding, const EdgeInsets.fromLTRB(12, 10, 12, 90));
      final scrollRect = tester.getRect(
        find.byKey(const ValueKey('app-page-scroll-view')),
      );
      expect(scrollRect.width, 360);
      expect(scrollRect.center.dx, 400);
      expect(scrollRect.top, greaterThanOrEqualTo(32));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AppPage background extends behind app bar and offsets content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        AppPage(
          appBar: AppBar(title: const Text('沉浸标题')),
          child: const Text('页面内容'),
        ),
      ),
    );

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    final contentTop = tester.getTopLeft(find.text('页面内容')).dy;

    expect(scaffold.extendBodyBehindAppBar, isTrue);
    expect(find.byKey(const ValueKey('page-background')), findsOneWidget);
    expect(contentTop, greaterThanOrEqualTo(appBarBottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'AppPage virtualized body refreshes without nested scroll views',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var refreshCount = 0;
      var builtItems = 0;

      await tester.pumpWidget(
        _testApp(
          AppPage.scrollableBody(
            onRefresh: () async => refreshCount++,
            bodyBuilder: (context, padding) => ListView.builder(
              key: const ValueKey('virtualized-list'),
              padding: padding,
              itemCount: 1000,
              itemBuilder: (context, index) {
                builtItems++;
                return SizedBox(height: 64, child: Text('项目 $index'));
              },
            ),
          ),
        ),
      );

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byKey(const ValueKey('virtualized-list')), findsOneWidget);
      expect(builtItems, lessThan(1000));

      await tester.drag(
        find.byKey(const ValueKey('virtualized-list')),
        const Offset(0, 240),
      );
      await tester.pumpAndSettle();
      expect(refreshCount, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AppPage resolves directional padding from ambient RTL', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: AppPage(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 20, 18),
            shellBottomPadding: 30,
            child: const Text('RTL 内容'),
          ),
        ),
      ),
    );

    final scrollView = tester.widget<SingleChildScrollView>(
      find.byKey(const ValueKey('app-page-scroll-view')),
    );
    expect(scrollView.padding, const EdgeInsets.fromLTRB(20, 10, 12, 48));
  });

  testWidgets('PageHeader renders optional action and invokes it', (
    tester,
  ) async {
    var actionCount = 0;

    await tester.pumpWidget(
      _testApp(
        PageHeader(
          eyebrow: 'OUR SPACE',
          title: '今天也要好好相爱',
          subtitle: '记录每一个值得珍藏的瞬间',
          action: IconButton(
            tooltip: '新增',
            onPressed: () => actionCount++,
            icon: const Icon(Icons.add_rounded),
          ),
        ),
      ),
    );

    expect(find.text('OUR SPACE'), findsOneWidget);
    expect(find.text('今天也要好好相爱'), findsOneWidget);
    expect(find.text('记录每一个值得珍藏的瞬间'), findsOneWidget);
    await tester.tap(find.byTooltip('新增'));
    expect(actionCount, 1);
  });

  testWidgets('PageHeader omits optional eyebrow subtitle and trailing', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const PageHeader(title: '只有标题')));

    expect(find.text('只有标题'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('page-header')),
        matching: find.byType(Text),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('page-header')),
        matching: find.byType(IconButton),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('IconWell exposes its semantic label', (tester) async {
    await tester.pumpWidget(
      _testApp(
        const Center(
          child: IconWell(
            icon: Icons.favorite_rounded,
            semanticLabel: '爱情',
            backgroundColor: AppColors.strawberrySoft,
            foregroundColor: AppColors.strawberryDeep,
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('爱情'), findsOneWidget);
    expect(find.byKey(const ValueKey('icon-well')), findsOneWidget);
  });

  testWidgets('IconWell applies configurable visual properties', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        const Center(
          child: IconWell(
            icon: Icons.star_rounded,
            semanticLabel: '收藏',
            size: 64,
            iconSize: 30,
            backgroundColor: AppColors.honeySoft,
            foregroundColor: AppColors.honeyDeep,
            borderRadius: 14,
          ),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find.byKey(const ValueKey('icon-well')),
    );
    final decoration = container.decoration! as BoxDecoration;
    final icon = tester.widget<Icon>(find.byIcon(Icons.star_rounded));

    expect(container.constraints!.maxWidth, 64);
    expect(container.constraints!.maxHeight, 64);
    expect(decoration.color, AppColors.honeySoft);
    expect(decoration.borderRadius, BorderRadius.circular(14));
    expect(icon.size, 30);
    expect(icon.color, AppColors.honeyDeep);
  });

  testWidgets('all RomanticButton variants invoke callbacks', (tester) async {
    var primaryCount = 0;
    var secondaryCount = 0;
    var dangerCount = 0;

    await tester.pumpWidget(
      _testApp(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RomanticButton.primary(
              label: '确认',
              onPressed: () => primaryCount++,
            ),
            RomanticButton.secondary(
              label: '稍后',
              onPressed: () => secondaryCount++,
            ),
            RomanticButton.danger(label: '删除', onPressed: () => dangerCount++),
          ],
        ),
      ),
    );

    await tester.tap(find.text('确认'));
    await tester.tap(find.text('稍后'));
    await tester.tap(find.text('删除'));

    expect(primaryCount, 1);
    expect(secondaryCount, 1);
    expect(dangerCount, 1);
  });

  testWidgets('RomanticButton loading state disables callback', (tester) async {
    var actionCount = 0;

    await tester.pumpWidget(
      _testApp(
        RomanticButton.primary(
          label: '提交',
          loading: true,
          onPressed: () => actionCount++,
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('romantic-button-loading')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('romantic-button')));
    expect(actionCount, 0);
  });

  testWidgets(
    'RomanticButton explicit disabled state has semantics and touch size',
    (tester) async {
      await tester.pumpWidget(
        _testApp(
          Center(
            child: RomanticButton.secondary(
              label: '不可用',
              onPressed: null,
              expanded: false,
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == '不可用',
        ),
      );
      final buttonRect = tester.getRect(
        find.byKey(const ValueKey('romantic-button')),
      );

      expect(semantics.flagsCollection.isButton, isTrue);
      expect(semantics.flagsCollection.isEnabled, Tristate.isFalse);
      expect(buttonRect.width, greaterThanOrEqualTo(52));
      expect(buttonRect.height, greaterThanOrEqualTo(52));

      await tester.tap(find.byKey(const ValueKey('romantic-button')));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('all RomanticButton variants meet accessible contrast', (
    tester,
  ) async {
    for (final button in [
      RomanticButton.primary(label: '确认', onPressed: () {}),
      RomanticButton.secondary(label: '稍后', onPressed: () {}),
      RomanticButton.danger(label: '删除', onPressed: () {}),
    ]) {
      await tester.pumpWidget(_testApp(button));

      final ink = tester.widget<Ink>(
        find.byKey(const ValueKey('romantic-button')),
      );
      final decoration = ink.decoration! as BoxDecoration;
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('romantic-button')),
          matching: find.byType(Text),
        ),
      );
      final foreground = text.style!.color!;

      if (decoration.gradient case LinearGradient gradient) {
        expect(gradient, AppColors.primaryGradient);
        _expectPreviewContrast(foreground, gradient.colors.first);
      } else if (decoration.color == AppColors.strawberrySoft) {
        _expectPreviewContrast(foreground, decoration.color!);
      } else {
        _expectAccessibleContrast(foreground, decoration.color!);
      }
    }
  });

  testWidgets('ContentState.error invokes retry', (tester) async {
    var retryCount = 0;

    await tester.pumpWidget(
      _testApp(
        ContentState.error(message: '暂时无法加载', onRetry: () => retryCount++),
      ),
    );

    expect(find.text('暂时无法加载'), findsOneWidget);
    await tester.tap(find.text('重新加载'));
    expect(retryCount, 1);
  });

  testWidgets('ContentState.loading renders progress and live message', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(ContentState.loading(message: '正在同步浪漫数据')),
    );

    expect(find.byKey(const ValueKey('content-state-loading')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('正在同步浪漫数据'), findsOneWidget);
    final semantics = tester.getSemantics(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == '正在同步浪漫数据',
      ),
    );
    expect(semantics.label, '正在同步浪漫数据');
    expect(semantics.flagsCollection.isLiveRegion, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new shared components render narrow with scaled text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: AppPage(
            child: Column(
              children: [
                PageHeader(
                  eyebrow: 'ROMANTIC',
                  title: '一段需要正常换行的页面标题',
                  subtitle: '在窄屏和大字号场景中仍然保持清晰且可以滚动',
                  action: IconButton(
                    tooltip: '新增',
                    onPressed: () {},
                    icon: const Icon(Icons.add_rounded),
                  ),
                ),
                const IconWell(
                  icon: Icons.favorite_rounded,
                  semanticLabel: '爱情',
                ),
                RomanticButton.primary(label: '继续', onPressed: () {}),
                ContentState.error(message: '加载失败', onRetry: () {}),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}

Widget _testApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: child),
  );
}

Future<void> _expectBadge(
  WidgetTester tester,
  StatusBadge badge, {
  required String label,
  required Color background,
  required Color foreground,
}) async {
  await tester.pumpWidget(_testApp(Center(child: badge)));

  final container = tester.widget<Container>(
    find.byKey(const ValueKey('status-badge')),
  );
  final decoration = container.decoration! as BoxDecoration;
  final text = tester.widget<Text>(find.text(label));

  expect(decoration.color, background);
  expect(text.style!.color, foreground);
}

Future<void> _expectBadgeContrast(
  WidgetTester tester,
  StatusBadge badge,
) async {
  await tester.pumpWidget(_testApp(Center(child: badge)));

  final container = tester.widget<Container>(
    find.byKey(const ValueKey('status-badge')),
  );
  final decoration = container.decoration! as BoxDecoration;
  final text = tester.widget<Text>(
    find.descendant(
      of: find.byKey(const ValueKey('status-badge')),
      matching: find.byType(Text),
    ),
  );

  _expectPreviewContrast(text.style!.color!, decoration.color!);
}

void _expectAccessibleContrast(Color foreground, Color background) {
  expect(
    _contrastRatio(foreground, background),
    greaterThanOrEqualTo(4.5),
    reason: '$foreground on $background must meet WCAG AA contrast',
  );
}

void _expectPreviewContrast(Color foreground, Color background) {
  expect(
    _contrastRatio(foreground, background),
    greaterThanOrEqualTo(3),
    reason:
        '$foreground on $background must preserve readable preview contrast',
  );
}

double _contrastRatio(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = lighter == foreground ? background : foreground;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}
