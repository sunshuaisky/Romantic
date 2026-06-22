import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum RomanticButtonVariant { primary, secondary, danger }

/// Shared pill button with loading, disabled, and semantic color variants.
class RomanticButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final RomanticButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final bool expanded;
  final bool compact;

  const RomanticButton._({
    super.key,
    required this.label,
    required this.onPressed,
    required this.variant,
    this.loading = false,
    this.icon,
    this.expanded = true,
    this.compact = false,
  });

  factory RomanticButton.primary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
    IconData? icon,
    bool expanded = true,
    bool compact = false,
  }) {
    return RomanticButton._(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: RomanticButtonVariant.primary,
      loading: loading,
      icon: icon,
      expanded: expanded,
      compact: compact,
    );
  }

  factory RomanticButton.secondary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
    IconData? icon,
    bool expanded = true,
    bool compact = false,
  }) {
    return RomanticButton._(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: RomanticButtonVariant.secondary,
      loading: loading,
      icon: icon,
      expanded: expanded,
      compact: compact,
    );
  }

  factory RomanticButton.danger({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
    IconData? icon,
    bool expanded = true,
    bool compact = false,
  }) {
    return RomanticButton._(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: RomanticButtonVariant.danger,
      loading: loading,
      icon: icon,
      expanded: expanded,
      compact: compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final colors = _colors(enabled);
    final button = Semantics(
      button: true,
      enabled: enabled,
      label: loading ? '$label，加载中' : label,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          key: const ValueKey('romantic-button'),
          decoration: BoxDecoration(
            color: colors.background,
            gradient: colors.gradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border),
            boxShadow: enabled && variant == RomanticButtonVariant.primary
                ? AppColors.primaryGlow(0.16)
                : null,
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: compact ? 36 : 52,
                minWidth: compact ? 44 : 52,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 14 : 22,
                  vertical: compact ? 7 : 12,
                ),
                child: Row(
                  mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading)
                      SizedBox(
                        key: const ValueKey('romantic-button-loading'),
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: colors.foreground,
                        ),
                      )
                    else if (icon != null)
                      Icon(
                        icon,
                        size: compact ? 18 : 20,
                        color: colors.foreground,
                      ),
                    if (loading || icon != null)
                      SizedBox(width: compact ? 7 : 10),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.foreground,
                          fontSize: compact ? 13 : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }

  _ButtonColors _colors(bool enabled) {
    if (!enabled) {
      return const _ButtonColors(
        background: AppColors.cream2,
        foreground: AppColors.soft,
        border: AppColors.line2,
      );
    }
    return switch (variant) {
      RomanticButtonVariant.primary => const _ButtonColors(
        foreground: AppColors.cream0,
        border: Colors.transparent,
        gradient: AppColors.primaryGradient,
      ),
      RomanticButtonVariant.secondary => const _ButtonColors(
        background: AppColors.strawberrySoft,
        foreground: AppColors.strawberryDeep,
        border: AppColors.strawberry,
      ),
      RomanticButtonVariant.danger => const _ButtonColors(
        background: AppColors.dangerSoft,
        foreground: AppColors.dangerDeep,
        border: AppColors.danger,
      ),
    };
  }
}

class _ButtonColors {
  final Color? background;
  final Color foreground;
  final Color border;
  final Gradient? gradient;

  const _ButtonColors({
    this.background,
    required this.foreground,
    required this.border,
    this.gradient,
  });
}
