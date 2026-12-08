import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum AppButtonVariant { dark, light, ghost, green, blue }

enum AppButtonSize { regular, small }

/// Pill-shaped button matching `.btn` variants in the Approachable prototype.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.dark,
    this.size = AppButtonSize.regular,
    this.trailing,
    this.leading,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? trailing;
  final Widget? leading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final height = size == AppButtonSize.regular ? 52.0 : 40.0;
    final fontSize = size == AppButtonSize.regular ? 16.0 : 14.0;

    final (bg, fg, border) = switch (variant) {
      AppButtonVariant.dark => (AppColors.ink, AppColors.white, null),
      AppButtonVariant.light => (AppColors.white, AppColors.ink, null),
      AppButtonVariant.ghost => (
          Colors.transparent,
          Theme.of(context).colorScheme.onSurface,
          BorderSide(
            color: Theme.of(context).colorScheme.onSurface,
            width: 1.5,
          ),
        ),
      AppButtonVariant.green => (AppColors.green, AppColors.white, null),
      AppButtonVariant.blue => (AppColors.white, AppColors.blue, null),
    };

    final disabled = onPressed == null;
    final effectiveBg =
        disabled && variant == AppButtonVariant.dark
            ? AppColors.ink.withValues(alpha: 0.38)
            : bg;

    final button = SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: Material(
        color: effectiveBg,
        shape: StadiumBorder(side: border ?? BorderSide.none),
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 8)],
                Text(
                  label,
                  style: AppTypography.button(color: fg, fontSize: fontSize),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
        ),
      ),
    );

    return button;
  }
}
