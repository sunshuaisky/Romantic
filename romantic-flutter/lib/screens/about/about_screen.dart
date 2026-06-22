import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/romantic_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPage(
      appBar: AppBar(title: const Text('关于')),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: AppColors.strawberrySoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.strawberry.withValues(alpha: 0.15),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: FittedBox(
                  child: Icon(
                    Icons.favorite_rounded,
                    color: AppColors.strawberry,
                    semanticLabel: 'Romantic 爱心标志',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Romantic',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            '把情侣日常变成可珍藏的小事',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 32),
          RomanticCard(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('设计理念', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 12),
                Text(
                  '温暖、清楚、轻松。每个任务和礼物都要让人愿意继续使用。',
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _AboutEntry(
            icon: Icons.info_outline_rounded,
            label: '版本 1.0.0',
            backgroundColor: AppColors.skySoft,
            foregroundColor: AppColors.skyDeep,
          ),
          const SizedBox(height: 12),
          _AboutEntry(
            icon: Icons.favorite_rounded,
            label: '隐私与使用说明',
            backgroundColor: AppColors.strawberrySoft,
            foregroundColor: AppColors.strawberryDeep,
            onTap: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('暂未开放')));
            },
          ),
        ],
      ),
    );
  }
}

class _AboutEntry extends StatelessWidget {
  const _AboutEntry({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RomanticCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 74),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icon, color: foregroundColor, size: 23),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
              if (onTap != null)
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
