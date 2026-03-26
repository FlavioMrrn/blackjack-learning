import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF8F1125),
      onPrimary: Colors.white,
      secondary: Color(0xFFB8892D),
      onSecondary: Color(0xFF241300),
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Color(0xFFF7F2EE),
      onSurface: Color(0xFF1C1512),
      primaryContainer: Color(0xFFF4D8DD),
      onPrimaryContainer: Color(0xFF3A0710),
      secondaryContainer: Color(0xFFF4E4BF),
      onSecondaryContainer: Color(0xFF342100),
      tertiary: Color(0xFF245C4A),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFD2EADF),
      onTertiaryContainer: Color(0xFF0D2B21),
      surfaceContainerHighest: Color(0xFFE7DDD7),
      onSurfaceVariant: Color(0xFF5B4D46),
      outline: Color(0xFF85736A),
      outlineVariant: Color(0xFFD1C3BB),
      shadow: Color(0x33000000),
      scrim: Color(0x66000000),
      inverseSurface: Color(0xFF352D29),
      onInverseSurface: Color(0xFFFBEFE8),
      inversePrimary: Color(0xFFFFB3BF),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: const Color(0xFFF3ECE7),
      cardBackground: Colors.white,
    );
  }

  static ThemeData dark() {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFE1455C),
      onPrimary: Color(0xFF3A0710),
      secondary: Color(0xFFD9B15A),
      onSecondary: Color(0xFF342100),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: Color(0xFF151112),
      onSurface: Color(0xFFF7ECE6),
      primaryContainer: Color(0xFF681221),
      onPrimaryContainer: Color(0xFFFDD9DF),
      secondaryContainer: Color(0xFF594109),
      onSecondaryContainer: Color(0xFFFBE7BC),
      tertiary: Color(0xFF71D1AE),
      onTertiary: Color(0xFF073726),
      tertiaryContainer: Color(0xFF114E3A),
      onTertiaryContainer: Color(0xFFD1F3E5),
      surfaceContainerHighest: Color(0xFF2A2021),
      onSurfaceVariant: Color(0xFFD8C2C0),
      outline: Color(0xFFA08C89),
      outlineVariant: Color(0xFF504345),
      shadow: Color(0x99000000),
      scrim: Color(0x99000000),
      inverseSurface: Color(0xFFF7ECE6),
      onInverseSurface: Color(0xFF231B1C),
      inversePrimary: Color(0xFF8F1125),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBackground: const Color(0xFF100C0D),
      cardBackground: const Color(0xFF1C1617),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBackground,
    required Color cardBackground,
  }) {
    final TextTheme textTheme = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
    ).textTheme.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme.copyWith(
        headlineSmall: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        labelStyle: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
        side: BorderSide.none,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBackground,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (Set<WidgetState> states) => textTheme.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
      dividerColor: scheme.outlineVariant,
    );
  }
}
