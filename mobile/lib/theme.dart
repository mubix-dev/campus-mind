import 'package:flutter/material.dart';

/// ALL colors of the app. Change one here and the whole app changes.
class AppColors {
  static const primary = Color(0xFF1E7566); // teal
  static const primaryDark = Color(0xFF0B3A32);
  static const accent = Color(0xFFA8E6A3); // mint
  static const background = Color(0xFFF4F6F2);
  static const border = Color(0xFFD6DDD6);
  static const textMuted = Color(0xFF4F5F57);
  static const text = Color(0xFF1D2A24);

  static const darkBackground = Color(0xFF0F1A17);
  static const darkSurface = Color(0xFF1A2723);
  static const darkBorder = Color(0xFF2E3D38);
  static const darkTextMuted = Color(0xFFA9B8B1);

  // Wellbeing bands
  static const good = Color(0xFF2E7D32);
  static const moderate = Color(0xFFF9A825);
  static const atRisk = Color(0xFFC62828);

  static Color band(String band) {
    if (band == 'good') return good;
    if (band == 'moderate') return moderate;
    return atRisk;
  }
}

/// The app's look (light + dark). Screens only use Theme.of(context).
class AppTheme {
  static ThemeData light = _build(dark: false);
  static ThemeData dark = _build(dark: true);

  static ThemeData _build({required bool dark}) {
    final surface = dark ? AppColors.darkSurface : Colors.white;
    final background = dark ? AppColors.darkBackground : AppColors.background;
    final border = dark ? AppColors.darkBorder : AppColors.border;
    final muted = dark ? AppColors.darkTextMuted : AppColors.textMuted;
    final text = dark ? Colors.white : AppColors.text;
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

    final colors = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: dark ? AppColors.accent : AppColors.primary,
      onPrimary: dark ? AppColors.primaryDark : Colors.white,
      surface: surface,
      onSurfaceVariant: muted,
      outline: border,
      outlineVariant: border,
      error: AppColors.atRisk,
    );

    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      textTheme: TextTheme(
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: text),
        headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: text),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: text),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text),
        bodyLarge: TextStyle(fontSize: 15, height: 1.4, color: text),
        bodyMedium: TextStyle(fontSize: 14, height: 1.4, color: text),
        bodySmall: TextStyle(fontSize: 12, height: 1.4, color: text),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: text),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: TextStyle(color: muted, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: muted),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: rounded,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: rounded,
          side: BorderSide(color: border),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.accent.withValues(alpha: dark ? 0.25 : 0.6),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.accent.withValues(alpha: dark ? 0.25 : 0.6),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: surface),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      listTileTheme: ListTileThemeData(iconColor: colors.primary),
      dividerTheme: DividerThemeData(color: border),
    );
  }
}
