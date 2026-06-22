import 'package:flutter/material.dart';

import 'page_background.dart';

typedef AppPageBodyBuilder =
    Widget Function(BuildContext context, EdgeInsets padding);

/// Shared mobile page shell with safe-area, scrolling, and refresh support.
class AppPage extends StatelessWidget {
  final Widget? child;
  final AppPageBodyBuilder? bodyBuilder;
  final PreferredSizeWidget? appBar;
  final Future<void> Function()? onRefresh;
  final EdgeInsetsGeometry padding;
  final double shellBottomPadding;
  final double? appBarBodyOffset;
  final double maxContentWidth;
  final bool scrollable;
  final AlignmentGeometry contentAlignment;
  final Widget? floatingActionButton;

  const AppPage({
    super.key,
    required this.child,
    this.appBar,
    this.onRefresh,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 24),
    this.shellBottomPadding = 0,
    this.appBarBodyOffset,
    this.maxContentWidth = 430,
    this.scrollable = true,
    this.contentAlignment = Alignment.center,
    this.floatingActionButton,
  }) : bodyBuilder = null,
       assert(scrollable || onRefresh == null);

  /// Page shell for virtualized scrollables such as ListView and CustomScrollView.
  ///
  /// The builder receives resolved content padding including shell bottom space.
  /// It must return the scrollable directly so pull-to-refresh can wrap it.
  const AppPage.scrollableBody({
    super.key,
    required this.bodyBuilder,
    this.appBar,
    this.onRefresh,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 24),
    this.shellBottomPadding = 0,
    this.appBarBodyOffset,
    this.maxContentWidth = 430,
    this.contentAlignment = Alignment.center,
    this.floatingActionButton,
  }) : child = null,
       scrollable = false;

  @override
  Widget build(BuildContext context) {
    final resolvedPadding = _withShellPadding(
      context,
      padding,
      shellBottomPadding,
    );
    final content = Align(
      alignment: contentAlignment,
      child: SizedBox(
        width: maxContentWidth,
        child: bodyBuilder != null
            ? _VirtualizedBody(
                bodyBuilder: bodyBuilder!,
                onRefresh: onRefresh,
                padding: resolvedPadding,
              )
            : scrollable
            ? _ScrollableContent(
                onRefresh: onRefresh,
                padding: resolvedPadding,
                child: child!,
              )
            : Padding(padding: resolvedPadding, child: child),
      ),
    );

    return Scaffold(
      appBar: appBar,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      floatingActionButton: floatingActionButton == null
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: shellBottomPadding),
              child: floatingActionButton,
            ),
      body: PageBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              top: appBarBodyOffset ?? appBar?.preferredSize.height ?? 0,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _ScrollableContent extends StatelessWidget {
  final Widget child;
  final Future<void> Function()? onRefresh;
  final EdgeInsets padding;

  const _ScrollableContent({
    required this.child,
    required this.onRefresh,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      key: const ValueKey('app-page-scroll-view'),
      physics: onRefresh == null
          ? const ClampingScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      padding: padding,
      child: child,
    );

    if (onRefresh == null) {
      return scrollView;
    }
    return RefreshIndicator(onRefresh: onRefresh!, child: scrollView);
  }
}

class _VirtualizedBody extends StatelessWidget {
  final AppPageBodyBuilder bodyBuilder;
  final Future<void> Function()? onRefresh;
  final EdgeInsets padding;

  const _VirtualizedBody({
    required this.bodyBuilder,
    required this.onRefresh,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final body = KeyedSubtree(
      key: const ValueKey('app-page-scrollable-body'),
      child: bodyBuilder(context, padding),
    );
    if (onRefresh == null) {
      return body;
    }
    return RefreshIndicator(onRefresh: onRefresh!, child: body);
  }
}

EdgeInsets _withShellPadding(
  BuildContext context,
  EdgeInsetsGeometry padding,
  double bottom,
) {
  final resolved = padding.resolve(Directionality.of(context));
  return resolved.copyWith(bottom: resolved.bottom + bottom);
}
