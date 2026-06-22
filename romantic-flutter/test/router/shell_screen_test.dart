import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:romantic_app/router/shell_screen.dart';
import 'package:romantic_app/theme/app_colors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoRouter router;

  setUp(() {
    router = GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) => ShellScreen(child: child),
          routes: [
            for (final route in const [
              '/',
              '/task',
              '/gift',
              '/me',
              '/tasks',
              '/gift-card',
            ])
              GoRoute(
                path: route,
                builder: (context, state) => Center(
                  child: Text(
                    state.matchedLocation,
                    key: ValueKey('page-${state.matchedLocation}'),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  });

  tearDown(() {
    router.dispose();
  });

  Future<void> pumpRouter(
    WidgetTester tester, {
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows four equal, always-visible navigation items', (
    tester,
  ) async {
    await pumpRouter(tester);

    expect(find.byKey(const ValueKey('floating-bottom-navigation')), findsOne);
    final navigation = tester.widget<Container>(
      find.byKey(const ValueKey('floating-bottom-navigation')),
    );
    final navigationDecoration = navigation.decoration! as BoxDecoration;
    expect(navigationDecoration.color, AppColors.cream0);
    expect(navigationDecoration.borderRadius, BorderRadius.circular(42));

    for (final label in const ['首页', '任务', '礼物', '我的']) {
      expect(find.text(label), findsOneWidget);
      expect(
        find.byKey(ValueKey('bottom-navigation-item-$label')),
        findsOneWidget,
      );
    }

    final itemWidths = [
      for (final label in const ['首页', '任务', '礼物', '我的'])
        tester
            .getSize(find.byKey(ValueKey('bottom-navigation-item-$label')))
            .width,
    ];
    expect(itemWidths.toSet(), hasLength(1));
  });

  testWidgets('marks the active item with key and selected semantics', (
    tester,
  ) async {
    await pumpRouter(tester);

    expect(find.byKey(const ValueKey('bottom-navigation-active-首页')), findsOne);
    final activeItem = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('bottom-navigation-active-首页')),
    );
    final activeDecoration = activeItem.decoration! as BoxDecoration;
    expect(activeDecoration.shape, BoxShape.circle);
    expect(activeDecoration.gradient, AppColors.primaryGradient);

    expect(
      tester.getSemantics(
        find.byKey(const ValueKey('bottom-navigation-item-首页')),
      ),
      matchesSemantics(
        label: '首页',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('tapping each item changes route and active state', (
    tester,
  ) async {
    await pumpRouter(tester);

    for (final destination in const [
      ('任务', '/task'),
      ('礼物', '/gift'),
      ('我的', '/me'),
      ('首页', '/'),
    ]) {
      await tester.tap(
        find.byKey(ValueKey('bottom-navigation-item-${destination.$1}')),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, destination.$2);
      expect(
        find.byKey(ValueKey('bottom-navigation-active-${destination.$1}')),
        findsOneWidget,
      );
    }
  });

  testWidgets('respects bottom safe area and narrow phone without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);

    await pumpRouter(tester);

    expect(tester.takeException(), isNull);
    final navBottom = tester
        .getBottomLeft(find.byKey(const ValueKey('floating-bottom-navigation')))
        .dy;
    expect(navBottom, lessThanOrEqualTo(640 - 24 - 12));

    for (final label in const ['首页', '任务', '礼物', '我的']) {
      final size = tester.getSize(
        find.byKey(ValueKey('bottom-navigation-item-$label')),
      );
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('adapts navigation height for 2x text scaling', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRouter(tester, textScaler: const TextScaler.linear(2));

    expect(tester.takeException(), isNull);
    final navigationSize = tester.getSize(
      find.byKey(const ValueKey('floating-bottom-navigation')),
    );
    expect(navigationSize.height, greaterThan(72));
    for (final label in const ['首页', '任务', '礼物', '我的']) {
      expect(
        tester
            .getSize(find.byKey(ValueKey('bottom-navigation-item-$label')))
            .height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('route prefixes without a path boundary keep home active', (
    tester,
  ) async {
    await pumpRouter(tester);

    for (final location in const ['/tasks', '/gift-card']) {
      router.go(location);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, location);
      expect(
        find.byKey(const ValueKey('bottom-navigation-active-首页')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('bottom-navigation-active-任务')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('bottom-navigation-active-礼物')),
        findsNothing,
      );
    }
  });
}
