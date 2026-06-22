import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;

  const ShellScreen({super.key, required this.child});

  static const _tabs = [
    _TabItem(path: '/', icon: Icons.favorite_rounded, label: '首页'),
    _TabItem(path: '/task', icon: Icons.checklist_rounded, label: '任务'),
    _TabItem(path: '/gift', icon: Icons.card_giftcard_rounded, label: '礼物'),
    _TabItem(path: '/me', icon: Icons.person_rounded, label: '我的'),
  ];

  int _currentIndex(String location) {
    for (int i = _tabs.length - 1; i >= 0; i--) {
      final path = _tabs[i].path;
      if (location == path || path != '/' && location.startsWith('$path/')) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _currentIndex(location);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: child,
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: bottomPadding + 12,
        ),
        child: Container(
          key: const ValueKey('floating-bottom-navigation'),
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.cream0,
            borderRadius: BorderRadius.circular(42),
            border: Border.all(color: AppColors.line),
            boxShadow: AppColors.softShadowMd,
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: List.generate(_tabs.length, (index) {
              final tab = _tabs[index];
              final isActive = index == currentIndex;
              return Expanded(
                child: _NavItem(
                  icon: tab.icon,
                  label: tab.label,
                  isActive: isActive,
                  onTap: () => context.go(tab.path),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: ValueKey('bottom-navigation-item-$label'),
      label: label,
      button: true,
      selected: isActive,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          excludeFromSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  key: isActive
                      ? ValueKey('bottom-navigation-active-$label')
                      : null,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isActive ? AppColors.primaryGradient : null,
                    color: isActive ? null : AppColors.cream1,
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isActive ? AppColors.cream0 : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: TextStyle(
                    color: isActive
                        ? AppColors.strawberryDeep
                        : AppColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final String path;
  final IconData icon;
  final String label;

  const _TabItem({required this.path, required this.icon, required this.label});
}
