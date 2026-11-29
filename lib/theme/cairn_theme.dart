import 'package:material_ui/material_ui.dart';

import 'cairn_colors.dart';
import 'cairn_spacing.dart';
import 'cairn_typography.dart';

/// ThemeData configuration matching the Cairn design system.
abstract final class CairnTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: CairnColors.background,
      canvasColor: CairnColors.background,
      colorScheme: const ColorScheme.dark(
        primary: CairnColors.primary,
        onPrimary: CairnColors.onPrimary,
        secondary: CairnColors.primary,
        onSecondary: CairnColors.onPrimary,
        surface: CairnColors.surface,
        onSurface: CairnColors.textPrimary,
        error: CairnColors.redBadgeText,
        onError: CairnColors.background,
        outline: CairnColors.border,
      ),
      dividerColor: CairnColors.borderSubtle,
      appBarTheme: AppBarTheme(
        backgroundColor: CairnColors.background,
        foregroundColor: CairnColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: CairnTypography.title(),
      ),
      cardTheme: CardThemeData(
        color: CairnColors.surfaceElevated.withValues(alpha: 0.68),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CairnRadius.card),
          side: const BorderSide(color: CairnColors.border, width: 1),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: CairnTypography.displayLarge(),
        displayMedium: CairnTypography.displayMedium(),
        headlineMedium: CairnTypography.headline(),
        titleLarge: CairnTypography.title(),
        titleMedium: CairnTypography.subtitle(),
        bodyLarge: CairnTypography.bodyLarge(),
        bodyMedium: CairnTypography.body(),
        labelLarge: CairnTypography.button(),
        bodySmall: CairnTypography.label(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CairnColors.surfaceElevated.withValues(alpha: 0.58),
        hintStyle: CairnTypography.bodyLarge(color: CairnColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CairnRadius.input),
          borderSide: BorderSide(
            color: CairnColors.textPrimary.withValues(alpha: 0.13),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CairnRadius.input),
          borderSide: BorderSide(
            color: CairnColors.primary.withValues(alpha: 0.82),
            width: 1.6,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CairnRadius.input),
          borderSide: BorderSide(
            color: CairnColors.textPrimary.withValues(alpha: 0.13),
            width: 1,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CairnColors.surfaceElevated,
        contentTextStyle: CairnTypography.body(color: CairnColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CairnRadius.md),
          side: const BorderSide(color: CairnColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
