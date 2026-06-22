import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Semantic rounded icon block used by cards, headers, and content states.
class IconWell extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final Color backgroundColor;
  final Color foregroundColor;
  final double size;
  final double iconSize;
  final double borderRadius;

  const IconWell({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.backgroundColor = AppColors.strawberrySoft,
    this.foregroundColor = AppColors.strawberry,
    this.size = 52,
    this.iconSize = 26,
    this.borderRadius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('icon-well'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(icon, size: iconSize, color: foregroundColor),
        ),
      ),
    );
  }
}
