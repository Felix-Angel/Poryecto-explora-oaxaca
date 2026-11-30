import 'package:flutter/material.dart';

class AppTheme {
  static const Color verde = Color(0xFF1B5E4B);
  static const Color verdeOscuro = Color(0xFF124235);
  static const Color terracota = Color(0xFFD06A4B);
  static const Color crema = Color(0xFFF7F5F1);
  static const Color superficie = Color(0xFFFFFFFF);
  static const Color tinta = Color(0xFF182320);
  static const Color tintaSuave = Color(0xFF66756F);
  static const Color borde = Color(0xFFE8E5DE);
  static const Color maiz = Color(0xFFE7B84B);
  static const Color turquesa = Color(0xFF2A8C88);
  static const Color bugambilia = Color(0xFFC65A7C);

  static ThemeData get theme {
    final base = ColorScheme.fromSeed(seedColor: verde, brightness: Brightness.light);
    final esquema = base.copyWith(
      primary: verde,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDDECE6),
      onPrimaryContainer: verdeOscuro,
      secondary: terracota,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFFBEAE4),
      onSecondaryContainer: const Color(0xFF7A3524),
      tertiary: maiz,
      tertiaryContainer: const Color(0xFFFFF4D6),
      onTertiaryContainer: const Color(0xFF5C4300),
      surface: superficie,
      onSurface: tinta,
      onSurfaceVariant: tintaSuave,
      outline: borde,
      outlineVariant: const Color(0xFFF0EDE7),
      surfaceContainerHighest: const Color(0xFFF1EFEA),
      error: const Color(0xFFC0392B),
    );

    final textTheme = ThemeData.light().textTheme.apply(bodyColor: tinta, displayColor: tinta);

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: crema,
      canvasColor: crema,
      textTheme: textTheme.copyWith(
        headlineLarge: textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.2, height: 1.1),
        headlineMedium: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.15),
        headlineSmall: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4, height: 1.2),
        titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3, height: 1.2),
        titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.1),
        titleSmall: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        bodyLarge: textTheme.bodyLarge?.copyWith(height: 1.55, color: tinta),
        bodyMedium: textTheme.bodyMedium?.copyWith(height: 1.55),
        bodySmall: textTheme.bodySmall?.copyWith(height: 1.45),
        labelLarge: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.1),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: crema,
        foregroundColor: tinta,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: tinta,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shadowColor: const Color(0x14182320),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFEAE7E0)),
        ),
        margin: EdgeInsets.zero,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: verde,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: textTheme.titleSmall?.copyWith(color: tinta, fontWeight: FontWeight.w700),
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: tintaSuave, height: 1.4),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFEAE7E0), thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: verde,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD5E0DA),
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tinta,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: Color(0xFFD9DDD8)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: Color(0xFF8A9690), fontWeight: FontWeight.w500),
        labelStyle: const TextStyle(color: tintaSuave, fontWeight: FontWeight.w500),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: borde)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: borde)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: verde, width: 1.8)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDC6B6B))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDC6B6B), width: 1.4)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF3F5F2),
        selectedColor: const Color(0xFFDDECE6),
        labelStyle: const TextStyle(color: tinta, fontWeight: FontWeight.w600, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: const BorderSide(color: Color(0xFFE3E8E4))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tinta,
        contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: tinta, fontWeight: FontWeight.w800),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: verde),
    );
  }
}
