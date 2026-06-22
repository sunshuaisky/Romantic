import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Warm paper card used throughout the mobile experience.
class RomanticCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool elevated;

  const RomanticCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 30,
    this.onTap,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      key: const ValueKey('romantic-card'),
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: radius,
        border: Border.all(color: AppColors.line),
        boxShadow: elevated ? AppColors.softShadowMd : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: Colors.transparent,
          child: onTap == null
              ? Padding(
                  padding: padding ?? const EdgeInsets.all(20),
                  child: child,
                )
              : InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: padding ?? const EdgeInsets.all(20),
                    child: child,
                  ),
                ),
        ),
      ),
    );
  }
}
