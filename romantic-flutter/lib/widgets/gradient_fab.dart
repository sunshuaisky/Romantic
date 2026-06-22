import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class GradientFab extends StatelessWidget {
  final String semanticLabel;
  final VoidCallback onPressed;
  final IconData icon;

  const GradientFab({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
    this.icon = Icons.add_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: Tooltip(
        message: semanticLabel,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: Ink(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: Color(0x2EEF6F8D),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Icon(icon, color: AppColors.cream0, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
