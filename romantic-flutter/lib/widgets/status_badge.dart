import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Compact status chip using the preview's semantic color families.
class StatusBadge extends StatelessWidget {
  final String text;
  final Color? backgroundColor;
  final Color? textColor;

  const StatusBadge({
    super.key,
    required this.text,
    this.backgroundColor,
    this.textColor,
  });

  factory StatusBadge.taskStatus(String status) {
    final theme = _taskStatusTheme[status] ?? _taskStatusTheme['pending']!;
    return StatusBadge(
      text: theme.label,
      backgroundColor: theme.background,
      textColor: theme.foreground,
    );
  }

  factory StatusBadge.exchangeStatus(String status) {
    final theme =
        _exchangeStatusTheme[status] ?? _exchangeStatusTheme['pending']!;
    return StatusBadge(
      text: theme.label,
      backgroundColor: theme.background,
      textColor: theme.foreground,
    );
  }

  factory StatusBadge.points(String text) {
    return StatusBadge(
      text: text,
      backgroundColor: AppColors.honeySoft,
      textColor: AppColors.honeyDeep,
    );
  }

  static const Map<String, _BadgeTheme> _taskStatusTheme = {
    'pending': _BadgeTheme(
      '待接受',
      AppColors.strawberrySoft,
      AppColors.strawberryDeep,
    ),
    'accepted': _BadgeTheme('已接受', AppColors.skySoft, AppColors.skyDeep),
    'in_progress': _BadgeTheme('进行中', AppColors.honeySoft, AppColors.honeyDeep),
    'completed': _BadgeTheme('待确认', AppColors.skySoft, AppColors.skyDeep),
    'confirmed': _BadgeTheme('已完成', AppColors.mintSoft, AppColors.mintDeep),
    'rejected': _BadgeTheme('已拒绝', AppColors.dangerSoft, AppColors.dangerDeep),
    'cancelled': _BadgeTheme('已取消', AppColors.cream2, AppColors.soft),
  };

  static const Map<String, _BadgeTheme> _exchangeStatusTheme = {
    'pending': _BadgeTheme('待确认', AppColors.skySoft, AppColors.skyDeep),
    'confirmed': _BadgeTheme('已确认', AppColors.mintSoft, AppColors.mintDeep),
    'completed': _BadgeTheme('已完成', AppColors.mintSoft, AppColors.mintDeep),
    'cancelled': _BadgeTheme('取消', AppColors.dangerSoft, AppColors.dangerDeep),
  };

  @override
  Widget build(BuildContext context) {
    final foreground = textColor ?? AppColors.strawberryDeep;

    return Container(
      key: const ValueKey('status-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.strawberrySoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: foreground.withValues(alpha: 0.18)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

class _BadgeTheme {
  final String label;
  final Color background;
  final Color foreground;

  const _BadgeTheme(this.label, this.background, this.foreground);
}
