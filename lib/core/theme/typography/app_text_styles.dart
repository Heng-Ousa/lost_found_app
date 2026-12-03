import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTextStyles {
  AppTextStyles._();

  static TextStyle _font({
    required bool isKhmer,
    required double fontSize,
    required FontWeight fontWeight,
    double height = 1.4,
    double? letterSpacing,
  }) {
    if (isKhmer) {
      return GoogleFonts.battambang(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
      );
    }

    return GoogleFonts.barlow(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme textTheme(String languageCode) {
    final isKhmer = languageCode == 'km';

    return TextTheme(
      // DISPLAY
      displayLarge: _font(
        isKhmer: isKhmer,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
      ),

      // lskjdfa
      displayMedium: _font(
        isKhmer: isKhmer,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      displaySmall: _font(
        isKhmer: isKhmer,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),

      // HEADLINES
      headlineLarge: _font(
        isKhmer: isKhmer,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      headlineMedium: _font(
        isKhmer: isKhmer,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      headlineSmall: _font(
        isKhmer: isKhmer,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),

      // TITLES
      titleLarge: _font(
        isKhmer: isKhmer,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: _font(
        isKhmer: isKhmer,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: _font(
        isKhmer: isKhmer,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),

      // BODY
      bodyLarge: _font(
        isKhmer: isKhmer,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: _font(
        isKhmer: isKhmer,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: _font(
        isKhmer: isKhmer,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),

      // LABELS
      labelLarge: _font(
        isKhmer: isKhmer,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: _font(
        isKhmer: isKhmer,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: _font(
        isKhmer: isKhmer,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
