import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'empty_state.dart';
import 'romantic_button.dart';

enum ContentStateVariant { loading, error }

/// Shared loading and retryable error presentation.
class ContentState extends StatelessWidget {
  final ContentStateVariant variant;
  final String message;
  final VoidCallback? onRetry;

  const ContentState._({
    super.key,
    required this.variant,
    required this.message,
    this.onRetry,
  });

  factory ContentState.loading({Key? key, String message = '正在加载'}) {
    return ContentState._(
      key: key,
      variant: ContentStateVariant.loading,
      message: message,
    );
  }

  factory ContentState.error({
    Key? key,
    required String message,
    VoidCallback? onRetry,
  }) {
    return ContentState._(
      key: key,
      variant: ContentStateVariant.error,
      message: message,
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (variant == ContentStateVariant.error) {
      return EmptyState(
        key: const ValueKey('content-state-error'),
        icon: Icons.cloud_off_rounded,
        title: '加载失败',
        subtitle: message,
        action: onRetry == null
            ? null
            : RomanticButton.secondary(
                label: '重新加载',
                onPressed: onRetry,
                expanded: false,
              ),
      );
    }

    return Semantics(
      label: message,
      liveRegion: true,
      excludeSemantics: true,
      child: Center(
        child: Padding(
          key: const ValueKey('content-state-loading'),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.strawberryDeep),
              const SizedBox(height: 16),
              Text(message, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
