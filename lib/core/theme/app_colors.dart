import 'package:flutter/material.dart';

/// Design system color tokens extracted from the Approachable prototype.
abstract final class AppColors {
  // Light surfaces & neutrals
  static const Color cream = Color(0xFFF3EEE6);
  static const Color creamSecondary = Color(0xFFE9E2D6);
  static const Color line = Color(0xFFDDD5C8);
  static const Color mute = Color(0xFF8A8580);
  static const Color white = Color(0xFFFFFFFF);

  // Dark surfaces & inks
  static const Color ink = Color(0xFF111111);
  static const Color inkSecondary = Color(0xFF1C1C1E);
  static const Color darkBackground = Color(0xFF0D0D0D);
  static const Color darkBorder = Color(0xFF2C2C2E);
  static const Color darkTabBorder = Color(0xFF2A2A2A);

  // Brand & accents
  static const Color green = Color(0xFF2F4A3F);
  static const Color blue = Color(0xFF1677FF);
  static const Color blueSecondary = Color(0xFF0A5BE0);

  // Frosted tab bar backgrounds
  static const Color tabBarLight = Color(0xEBFFFFFF); // 92% white
  static const Color tabBarDark = Color(0xEB111111); // 92% ink

  // Avatar gradient tokens (g1 - g6)
  static const LinearGradient avatarG1 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD9A77F), Color(0xFF8B5A3C)],
  );

  static const LinearGradient avatarG2 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6B4F3A), Color(0xFF2E2018)],
  );

  static const LinearGradient avatarG3 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC9B39A), Color(0xFF7D6650)],
  );

  static const LinearGradient avatarG4 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA77B5B), Color(0xFF4A3020)],
  );

  static const LinearGradient avatarG5 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE2C3A5), Color(0xFFA0785A)],
  );

  static const LinearGradient avatarG6 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8C6D55), Color(0xFF3B2A1E)],
  );
}
