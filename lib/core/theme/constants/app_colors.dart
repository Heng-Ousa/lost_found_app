import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // COMMON COLORS
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Colors.transparent;

  // LIGHT COLORS
  static const primary = Color(0xFFFFC400);
  static const secondary = Color(0xFF334155);
  static const tertiary = Color(0xFF0F766E);

  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textOnPrimary = Color(0xFF111111);

  static const border = Color(0xFFE2E8F0);
  static const borderLight = Color(0xFFF1F5F9);

  static const error = Color(0xFFDC2626);
  static const errorLight = Color(0xFFFEE2E2);

  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF0284C7);

  static const primaryContainer = Color(0xFFFFF3C4);
  static const onPrimaryContainer = Color(0xFF5C4500);

  static const secondaryContainer = Color(0xFFE2E8F0);
  static const onSecondaryContainer = Color(0xFF1E293B);

  static const tertiaryContainer = Color(0xFFCCFBF1);
  static const onTertiaryContainer = Color(0xFF134E4A);

  static const onErrorContainer = Color(0xFF991B1B);

 
  // DARK COLORS
  static const darkPrimary = Color(0xFFFFD54F);
  static const darkOnPrimary = Color(0xFF332700);
  static const darkPrimaryContainer = Color(0xFF5C4500);
  static const darkOnPrimaryContainer = Color(0xFFFFF3C4);

  static const darkSecondary = Color(0xFFCBD5E1);
  static const darkOnSecondary = Color(0xFF1E293B);
  static const darkSecondaryContainer = Color(0xFF334155);
  static const darkOnSecondaryContainer = Color(0xFFE2E8F0);

  static const darkTertiary = Color(0xFF5EEAD4);
  static const darkOnTertiary = Color(0xFF042F2E);
  static const darkTertiaryContainer = Color(0xFF115E59);
  static const darkOnTertiaryContainer = Color(0xFFCCFBF1);

  static const darkError = Color(0xFFFCA5A5);
  static const darkOnError = Color(0xFF450A0A);
  static const darkErrorContainer = Color(0xFF7F1D1D);
  static const darkOnErrorContainer = Color(0xFFFEE2E2);

  static const darkBackground = Color(0xFF020617);
  static const darkSurface = Color(0xFF0F172A);
  static const darkSurfaceVariant = Color(0xFF1E293B);

  static const darkOnSurface = Color(0xFFF8FAFC);
  static const darkOnSurfaceVariant = Color(0xFFCBD5E1);

  static const darkOutline = Color(0xFF475569);
  static const darkOutlineVariant = Color(0xFF334155);
}
