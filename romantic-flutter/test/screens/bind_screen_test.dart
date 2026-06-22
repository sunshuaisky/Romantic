import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:romantic_app/core/network/api_client.dart';
import 'package:romantic_app/models/couple.dart';
import 'package:romantic_app/providers/couple_provider.dart';
import 'package:romantic_app/screens/couple/bind_screen.dart';
import 'package:romantic_app/theme/app_theme.dart';

class _TestCoupleNotifier extends CoupleNotifier {
  @override
  Future<InviteResult> generateInvite() async => const InviteResult(
    inviteCode: 'LOVE26',
    expiresAt: '2026-06-14T18:30:00.000',
  );
}

class _PendingInviteNotifier extends CoupleNotifier {
  final completer = Completer<InviteResult>();

  @override
  Future<InviteResult> generateInvite() => completer.future;
}

class _ErrorInviteNotifier extends CoupleNotifier {
  @override
  Future<InviteResult> generateInvite() => Future.error('boom');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ApiClient.init(baseUrl: 'http://localhost'));

  Future<void> pumpBind(
    WidgetTester tester, {
    TextScaler textScaler = TextScaler.noScaling,
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const BindScreen(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows invite presentation and segmented control', (
    tester,
  ) async {
    await pumpBind(tester);

    expect(find.text('只需要一步，把两个人连在一起'), findsOneWidget);
    expect(find.text('邀请或接受邀请'), findsOneWidget);
    final headerTitle = tester.widget<Text>(find.text('邀请或接受邀请'));
    expect(headerTitle.style?.fontSize, 26);
    expect(find.text('邀请对方'), findsOneWidget);
    expect(find.text('接受邀请'), findsOneWidget);
    expect(find.text('邀请 TA 一起'), findsOneWidget);
    expect(find.text('生成邀请码，分享给你的另一半'), findsOneWidget);
    expect(find.text('生成邀请码'), findsOneWidget);
    expect(find.text('绑定后可一起完成任务、兑换礼物'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('bind-segment-invite-active')),
      findsOneWidget,
    );
    final appBarBottom = tester.getBottomLeft(find.text('情侣绑定')).dy;
    final headerTop = tester.getTopLeft(find.text('只需要一步，把两个人连在一起')).dy;
    expect(headerTop, greaterThanOrEqualTo(appBarBottom + 8));
    expect(headerTop, lessThan(90));
  });

  testWidgets('switches to accept mode with one input and six visual cells', (
    tester,
  ) async {
    await pumpBind(tester);

    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();

    expect(find.byKey(const ValueKey('bind-segment-accept-active')), findsOne);
    expect(find.text('输入对方的邀请码完成绑定'), findsOneWidget);
    expect(find.byKey(const ValueKey('invite-code-input')), findsOneWidget);
    for (var index = 0; index < 6; index++) {
      expect(find.byKey(ValueKey('invite-code-cell-$index')), findsOneWidget);
    }
    expect(find.text('确认绑定'), findsOneWidget);
  });

  testWidgets('tapping a visual cell focuses the single mobile input', (
    tester,
  ) async {
    await pumpBind(tester);
    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();

    await tester.ensureVisible(
      find.byKey(const ValueKey('invite-code-cell-3')),
    );
    await tester.tap(find.byKey(const ValueKey('invite-code-cell-3')));
    await tester.pump();

    final input = tester.widget<TextField>(
      find.byKey(const ValueKey('invite-code-input')),
    );
    expect(input.focusNode!.hasFocus, isTrue);
    expect(input.controller!.selection.baseOffset, 0);
  });

  testWidgets('pastes a full code across fields and uppercases it', (
    tester,
  ) async {
    await pumpBind(tester);
    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();

    await tester.enterText(
      find.byKey(const ValueKey('invite-code-input')),
      'loVe26',
    );
    await tester.pump();

    for (final entry in ['L', 'O', 'V', 'E', '2', '6'].indexed) {
      expect(find.text(entry.$2), findsOneWidget);
    }
  });

  testWidgets('single input supports mobile edit and backspace behavior', (
    tester,
  ) async {
    await pumpBind(tester);
    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('invite-code-input')),
      'LOVE26',
    );
    await tester.pump();

    await tester.enterText(
      find.byKey(const ValueKey('invite-code-input')),
      'LOVE2',
    );
    await tester.pump();

    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('invite-code-input')))
          .controller!
          .text,
      'LOVE2',
    );
    expect(find.text('6'), findsNothing);
  });

  testWidgets('invite code exposes one actionable labeled input with value', (
    tester,
  ) async {
    final semanticsHandle = tester.ensureSemantics();
    await pumpBind(tester);
    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('invite-code-cell-0')),
    );
    await tester.pump();

    await tester.enterText(
      find.byKey(const ValueKey('invite-code-input')),
      'love26',
    );
    await tester.pump();

    expect(find.byType(EditableText), findsOneWidget);
    final inputSemanticWidgets = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((widget) => widget.properties.textField == true)
        .toList();
    expect(inputSemanticWidgets, hasLength(1));
    expect(inputSemanticWidgets.single.properties.label, '6位邀请码');
    expect(inputSemanticWidgets.single.properties.value, 'LOVE26');
    expect(inputSemanticWidgets.single.properties.onTap, isNotNull);
    expect(
      find.byKey(const ValueKey('invite-code-input-semantics')),
      findsOneWidget,
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    inputSemanticWidgets.single.properties.onTap!();
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('invite-code-input')))
          .focusNode!
          .hasFocus,
      isTrue,
    );

    for (var index = 0; index < 6; index++) {
      final semantics = tester.widget<Semantics>(
        find.byKey(ValueKey('invite-code-semantics-$index')),
      );
      expect(semantics.properties.label, '邀请码第${index + 1}位，共6位');
      expect(semantics.properties.textField, isNot(true));
      expect(semantics.properties.readOnly, isNot(false));
      expect(semantics.properties.sortKey, isNotNull);
    }
    semanticsHandle.dispose();
  });

  testWidgets('incomplete code keeps submit tappable and shows validation', (
    tester,
  ) async {
    await pumpBind(tester);
    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();

    await tester.ensureVisible(find.text('确认绑定'));
    await tester.tap(find.text('确认绑定'));
    await tester.pump();

    expect(find.text('请输入6位邀请码'), findsOneWidget);
  });

  testWidgets('generates an invite and copies it with confirmation', (
    tester,
  ) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText =
              (call.arguments as Map<Object?, Object?>)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpBind(
      tester,
      overrides: [coupleProvider.overrideWith((ref) => _TestCoupleNotifier())],
    );

    await tester.ensureVisible(find.text('生成邀请码'));
    await tester.tap(find.text('生成邀请码'));
    await tester.pumpAndSettle();
    expect(find.text('LOVE26'), findsOneWidget);
    expect(find.text('复制邀请码'), findsOneWidget);

    await tester.ensureVisible(find.text('复制邀请码'));
    await tester.tap(find.text('复制邀请码'));
    await tester.pump();

    expect(copiedText, 'LOVE26');
    expect(find.text('已复制'), findsOneWidget);
  });

  testWidgets(
    'invite generation completion after unmount has no lifecycle error',
    (tester) async {
      final notifier = _PendingInviteNotifier();
      await pumpBind(
        tester,
        overrides: [coupleProvider.overrideWith((ref) => notifier)],
      );
      await tester.ensureVisible(find.text('生成邀请码'));
      await tester.tap(find.text('生成邀请码'));
      await tester.pump();

      await tester.pumpWidget(const SizedBox());
      notifier.completer.complete(
        const InviteResult(
          inviteCode: 'LOVE26',
          expiresAt: '2026-06-14T18:30:00.000',
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('invite generation errors show feedback', (tester) async {
    await pumpBind(
      tester,
      overrides: [coupleProvider.overrideWith((ref) => _ErrorInviteNotifier())],
    );
    await tester.ensureVisible(find.text('生成邀请码'));
    await tester.tap(find.text('生成邀请码'));
    await tester.pump();

    expect(find.text('生成邀请码失败: boom'), findsOneWidget);
  });

  testWidgets('renders accept mode on narrow scaled phone without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpBind(tester, textScaler: const TextScaler.linear(2));
    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();
    await tester.drag(
      find.byKey(const ValueKey('app-page-scroll-view')),
      const Offset(0, -300),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('确认绑定'), findsOneWidget);
  });

  testWidgets('handles keyboard inset without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await pumpBind(tester);
    await tester.tap(find.byKey(const ValueKey('bind-segment-accept')));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('invite-code-cell-0')),
    );
    await tester.tap(find.byKey(const ValueKey('invite-code-cell-0')));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('invite-code-input')))
          .focusNode!
          .hasFocus,
      isTrue,
    );
    await tester.ensureVisible(find.text('确认绑定'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('确认绑定').hitTestable(), findsOneWidget);
  });
}
