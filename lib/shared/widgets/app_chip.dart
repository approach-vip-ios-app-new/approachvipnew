import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Selectable pill chip matching `.chip` in the Approachable prototype.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.darkSurface = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool darkSurface;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color border;

    if (darkSurface) {
      bg = selected ? AppColors.white : AppColors.inkSecondary;
      fg = selected ? AppColors.ink : AppColors.white;
      border = selected ? AppColors.white : AppColors.darkBorder;
    } else {
      bg = selected ? AppColors.ink : AppColors.white;
      fg = selected ? AppColors.white : AppColors.ink;
      border = selected ? AppColors.ink : AppColors.line;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
