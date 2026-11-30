import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Light theme only, matching the web app: white cards without borders or
/// shadows on a light background, set in Poppins.
abstract final class AppTheme {
  static const cardRadius = 16.0;
  static const controlRadius = 12.0;

  static ThemeData get light {
    final base = ThemeData(colorScheme: _colorScheme, scaffoldBackgroundColor: AppColors.background);
    final textTheme = GoogleFonts.poppinsTextTheme(_weighted(base.textTheme)).apply(
      bodyColor: AppColors.foreground,
      displayColor: AppColors.foreground,
    );
    final controlShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(controlRadius));
    final buttonText = textTheme.labelLarge;

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: GoogleFonts.poppinsTextTheme(base.primaryTextTheme),
      dividerColor: AppColors.border,
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        surfaceTintColor: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(cardRadius))),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size(64, 48),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.foreground,
          backgroundColor: AppColors.card,
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size(64, 48),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary, shape: controlShape, textStyle: buttonText),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.card,
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: _inputBorder(AppColors.border),
        enabledBorder: _inputBorder(AppColors.border),
        focusedBorder: _inputBorder(AppColors.primary, width: 2),
        errorBorder: _inputBorder(AppColors.destructive),
        focusedErrorBorder: _inputBorder(AppColors.destructive, width: 2),
      ),
    );
  }

  /// Poppins ships one file per weight and google_fonts picks it here. Changing
  /// the weight later with `copyWith` gives a fake bold, so use
  /// `GoogleFonts.poppins(textStyle: style, fontWeight: ...)` instead.
  static TextTheme _weighted(TextTheme base) => base.copyWith(
    headlineLarge: base.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
    headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
    headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
  );

  static const _colorScheme = ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.accent,
    onPrimaryContainer: AppColors.onAccent,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.accent,
    onSecondaryContainer: AppColors.onAccent,
    error: AppColors.destructive,
    onError: AppColors.onPrimary,
    errorContainer: AppColors.error,
    onErrorContainer: AppColors.onError,
    surface: AppColors.card,
    onSurface: AppColors.foreground,
    onSurfaceVariant: AppColors.mutedForeground,
    outline: AppColors.border,
    outlineVariant: AppColors.border,
    surfaceTint: AppColors.card,
  );

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(controlRadius),
    borderSide: BorderSide(color: color, width: width),
  );
}
