import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Page title hierarchy with an optional trailing action.
class PageHeader extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final String? subtitle;
  final Widget? action;
  final TextStyle? titleStyle;

  const PageHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.subtitle,
    this.action,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      key: const ValueKey('page-header'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.soft,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(title, style: titleStyle ?? theme.textTheme.headlineLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        if (action != null) ...[
          const SizedBox(width: 12),
          Align(alignment: Alignment.topRight, child: action!),
        ],
      ],
    );
  }
}
