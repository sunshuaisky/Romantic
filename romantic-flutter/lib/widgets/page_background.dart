import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Cream page background with decorative, non-interactive color blobs.
class PageBackground extends StatelessWidget {
  final Widget child;

  const PageBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('page-background'),
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            key: ValueKey('page-background-blobs'),
            ignoring: true,
            child: ExcludeSemantics(child: _BackgroundBlobs()),
          ),
          child,
        ],
      ),
    );
  }
}

class _BackgroundBlobs extends StatelessWidget {
  const _BackgroundBlobs();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        children: const [
          Positioned(
            left: -36,
            top: -2,
            child: _Blob(size: 188, color: AppColors.strawberrySoft, opacity: 0.58),
          ),
          Positioned(
            right: -58,
            top: 68,
            child: _Blob(size: 184, color: AppColors.mintSoft, opacity: 0.66),
          ),
          Positioned(
            right: -82,
            bottom: -80,
            child: _Blob(size: 264, color: AppColors.honeySoft, opacity: 0.44),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;

  const _Blob({required this.size, required this.color, this.opacity = 0.58});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }
}
