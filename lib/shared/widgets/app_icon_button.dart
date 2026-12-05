import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Circular icon button matching `.iconbtn` in headers and overlays.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 40,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.badgeCount,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.white;
    final border = borderColor ?? AppColors.line;
    final fg = iconColor ?? AppColors.ink;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Material(
            color: bg,
            shape: CircleBorder(side: BorderSide(color: border)),
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: Icon(icon, size: size * 0.48, color: fg),
            ),
          ),
        ),
        if (badgeCount != null && badgeCount! > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badgeCount',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
