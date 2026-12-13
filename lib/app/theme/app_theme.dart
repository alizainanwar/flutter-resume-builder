import 'package:flutter/material.dart';

/// Flat, solid-colour design system. No gradients anywhere.
abstract final class AppColors {
  static const ink = Color(0xFF141A2E);
  static const navy = Color(0xFF16233F);
  static const navySoft = Color(0xFF22345C);
  static const gold = Color(0xFFC9A227);
  static const goldSoft = Color(0xFFF6ECD2);
  static const background = Color(0xFFF7F5F0);
  static const surface = Colors.white;
  static const muted = Color(0xFF6B7280);
  static const line = Color(0xFFE7E2D6);
  static const teal = Color(0xFF0E7C7B);
  static const tealSoft = Color(0xFFDDEEEC);
  static const coral = Color(0xFFE4572E);
  static const coralSoft = Color(0xFFFBE3DA);
  static const violet = Color(0xFF5B4BC4);
  static const violetSoft = Color(0xFFE6E2FA);
  static const green = Color(0xFF2E7D4F);
  static const greenSoft = Color(0xFFDFF0E5);
  static const blue = Color(0xFF2563EB);
  static const blueSoft = Color(0xFFDCE8FD);
  static const pink = Color(0xFFC2437E);
  static const pinkSoft = Color(0xFFF9E0EC);
}

abstract final class AppSpacing {
  static const xs = 6.0;
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadius {
  static const card = 20.0;
  static const field = 14.0;
  static const pill = 999.0;
}

List<BoxShadow> softShadow([double opacity = 0.06]) => [
  BoxShadow(
    color: AppColors.ink.withValues(alpha: opacity),
    blurRadius: 24,
    offset: const Offset(0, 10),
  ),
];

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.navy,
    secondary: AppColors.gold,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.coral,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        height: 1.08,
        letterSpacing: -0.6,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      bodyMedium: TextStyle(fontSize: 14.5, color: AppColors.ink, height: 1.45),
      bodySmall: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: const TextStyle(color: Color(0xFF9AA1B1), fontSize: 14.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.6),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.navy,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
