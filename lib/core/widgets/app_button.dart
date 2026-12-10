import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_dimensions.dart';

/// Visual variant for [AppButton].
enum AppButtonVariant {
  primary,
  secondary,
}

/// Reusable 48px-tall action button with loading and disabled states.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == AppButtonVariant.primary
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppDimensions.iconSizeSm),
                const SizedBox(width: AppDimensions.spacingSm),
              ],
              Text(label),
            ],
          );

    return SizedBox(
      height: AppDimensions.buttonHeight,
      width: double.infinity,
      child: switch (variant) {
        AppButtonVariant.primary => ElevatedButton(
            onPressed: effectiveOnPressed,
            child: child,
          ),
        AppButtonVariant.secondary => OutlinedButton(
            onPressed: effectiveOnPressed,
            child: child,
          ),
      },
    );
  }
}

