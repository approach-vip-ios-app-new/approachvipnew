import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Platform-strict typography tokens matching the Approachable prototype:
/// - iOS: Didot (serif wordmark), native SF Pro (sans UI), Menlo (mono codes)
/// - Android / other: BodoniModa (serif wordmark), Inter (sans UI), monospace
abstract final class AppTypography {
  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  /// Null on iOS so Flutter uses the native SF Pro system font.
  static String? get sansFamily => _isIOS ? null : 'Inter';

  static List<String> get sansFallback =>
      _isIOS ? const ['Inter'] : const ['Roboto', 'sans-serif'];

  static String get serifFamily => _isIOS ? 'Didot' : 'BodoniModa';

  static List<String> get serifFallback =>
      _isIOS ? const ['BodoniModa', 'Georgia'] : const ['Georgia', 'serif'];

  static String get monoFamily => _isIOS ? 'Menlo' : 'monospace';

  static List<String> get monoFallback => const ['monospace'];

  static TextStyle wordmark({
    double fontSize = 32,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: serifFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.01 * fontSize,
        color: color,
      );

  static TextStyle pageTitle({Color? color, double fontSize = 32}) => TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: serifFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.01 * fontSize,
        color: color,
      );

  static TextStyle sectionTitle({Color? color}) => TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle body({Color? color}) => TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle button({Color? color, double fontSize = 16}) => TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle inviteCode({
    double fontSize = 18,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: monoFamily,
        fontFamilyFallback: monoFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.12 * fontSize,
        color: color,
      );
}
