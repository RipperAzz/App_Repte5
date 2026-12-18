import 'package:material_ui/material_ui.dart';

import '../../features/dashboard/domain/enums/health_enums.dart';

/// Visual tokens for a given [HealthStatus] with high-contrast accessibility.
class StatusPalette {
  const StatusPalette({
    required this.background,
    required this.border,
    required this.accent,
    required this.foreground,
    required this.badgeBackground,
    required this.icon,
  });

  final Color background;
  final Color border;
  final Color accent;
  final Color foreground;
  final Color badgeBackground;
  final IconData icon;
}

/// Eurecat warm-cream, deep-plum & sage-green theme matching the UI mockups.
abstract final class AppTheme {
  static const Color canvas = Color(0xFFFAF9F4);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF17231C);
  static const Color textSecondary = Color(0xFF5A655E);
  static const Color divider = Color(0xFFE6E4DC);

  // Eurecat brand colors from UI templates
  static const Color headerDarkStart = Color(0xFF1B0F26);
  static const Color headerDarkMid = Color(0xFF2B183B);
  static const Color headerDarkEnd = Color(0xFF3E254E);
  static const Color primaryPlum = Color(0xFF44324E);
  static const Color primaryBlue = primaryPlum;
  static const Color goldTag = Color(0xFFC9B58A);
  static const Color sagePill = Color(0xFFE5EEE4);
  static const Color sageText = Color(0xFF203626);

  // Warning / "Possibles afeccions" card palette
  static const Color warningCardBg = Color(0xFFFDF6E4);
  static const Color warningCardBorder = Color(0xFFF0DCAB);
  static const Color warningBadgeBg = Color(0xFFF5E2B8);
  static const Color warningText = Color(0xFF5C4212);

  static const StatusPalette greenPalette = StatusPalette(
    background: Color(0xFFE8F2EA),
    border: Color(0xFF246A3C),
    accent: Color(0xFF246A3C),
    foreground: Color(0xFF143D22),
    badgeBackground: Color(0xFFD1E7D5),
    icon: Icons.check_circle_rounded,
  );

  static const StatusPalette bluePalette = StatusPalette(
    background: Color(0xFFE8F2FC),
    border: Color(0xFF1D63B8),
    accent: Color(0xFF1D63B8),
    foreground: Color(0xFF0F3A70),
    badgeBackground: Color(0xFFD0E4FA),
    icon: Icons.water_drop_rounded,
  );

  static const StatusPalette amberPalette = StatusPalette(
    background: warningCardBg,
    border: Color(0xFFC28114),
    accent: Color(0xFFB36E08),
    foreground: warningText,
    badgeBackground: warningBadgeBg,
    icon: Icons.warning_amber_rounded,
  );

  static const StatusPalette redPalette = StatusPalette(
    background: Color(0xFFFCE8E6),
    border: Color(0xFFC5221F),
    accent: Color(0xFFC5221F),
    foreground: Color(0xFF6B0F0D),
    badgeBackground: Color(0xFFFAD2CF),
    icon: Icons.error_rounded,
  );

  static const StatusPalette unknownPalette = StatusPalette(
    background: Color(0xFFF1F2EE),
    border: Color(0xFF68706B),
    accent: Color(0xFF555E58),
    foreground: Color(0xFF252E28),
    badgeBackground: Color(0xFFE4E6DF),
    icon: Icons.help_outline_rounded,
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [headerDarkStart, headerDarkMid, headerDarkEnd],
  );

  /// Maps a [HealthStatus] to its accessible high-contrast palette.
  static StatusPalette paletteFor(HealthStatus status) {
    switch (status) {
      case HealthStatus.green:
        return greenPalette;
      case HealthStatus.blue:
        return bluePalette;
      case HealthStatus.amber:
        return amberPalette;
      case HealthStatus.red:
        return redPalette;
      case HealthStatus.unknown:
        return unknownPalette;
    }
  }

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primaryPlum,
      onPrimary: Colors.white,
      secondary: sageText,
      onSecondary: Colors.white,
      error: Color(0xFFC5221F),
      onError: Colors.white,
      surface: cardSurface,
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: cardSurface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: divider, width: 1.2),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: const TextStyle(color: Color(0xFF9AA09B), fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: divider, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: divider, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryPlum, width: 1.6),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: const BorderSide(color: Color(0xFFB5B8B1), width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryPlum;
          }
          return Colors.transparent;
        }),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        indicatorColor: sagePill,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? sageText : textSecondary,
          );
        }),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: textPrimary,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          height: 1.25,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          height: 1.3,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: textSecondary,
          height: 1.35,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryPlum,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 46),
          textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: cardSurface,
          foregroundColor: textPrimary,
          minimumSize: const Size(48, 46),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          side: const BorderSide(color: divider, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(color: divider, thickness: 1),
    );
  }
}
