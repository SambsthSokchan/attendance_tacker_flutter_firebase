import 'package:material_ui/material_ui.dart';

/// Color tokens for the Attendance Tracker application.
abstract final class AppColors {
  static const Color primary = Color(0xFF1C5FE6);
  static const Color softBlue = Color(0xFFE8F0FE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color error = Color(0xFFDC2626);

  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkSoftBlue = Color(0xFF1E3A5F);
  static const Color darkSurface = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
}

/// Application theme configuration using Material 3.
abstract final class AppTheme {
  static const double _controlRadius = 12;
  static const double _cardRadius = 16;

  static ThemeData get lightTheme => _buildTheme(
        const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.primary,
          onPrimary: AppColors.surface,
          primaryContainer: AppColors.softBlue,
          onPrimaryContainer: AppColors.primary,
          secondary: AppColors.softBlue,
          onSecondary: AppColors.primary,
          secondaryContainer: AppColors.softBlue,
          onSecondaryContainer: AppColors.primary,
          error: AppColors.error,
          onError: AppColors.surface,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          onSurfaceVariant: AppColors.textSecondary,
          outline: AppColors.border,
          outlineVariant: AppColors.border,
        ),
        scaffoldColor: AppColors.surface,
        cardColor: AppColors.surface,
      );

  static ThemeData get darkTheme => _buildTheme(
        const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkSurface,
          primaryContainer: AppColors.darkSoftBlue,
          onPrimaryContainer: AppColors.darkPrimary,
          secondary: AppColors.darkSoftBlue,
          onSecondary: AppColors.darkPrimary,
          secondaryContainer: AppColors.darkSoftBlue,
          onSecondaryContainer: AppColors.darkPrimary,
          error: AppColors.error,
          onError: AppColors.darkTextPrimary,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkTextPrimary,
          onSurfaceVariant: AppColors.darkTextSecondary,
          outline: AppColors.darkBorder,
          outlineVariant: AppColors.darkBorder,
        ),
        scaffoldColor: AppColors.darkSurface,
        cardColor: AppColors.darkCard,
      );

  static ThemeData _buildTheme(
    ColorScheme colorScheme, {
    required Color scaffoldColor,
    required Color cardColor,
  }) {

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_controlRadius),
    );

    OutlineInputBorder inputBorder(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(_controlRadius),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldColor,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.primaryContainer,
          disabledForegroundColor: colorScheme.onSurfaceVariant,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          backgroundColor: cardColor,
          side: BorderSide(color: colorScheme.outline),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        border: inputBorder(colorScheme.outline),
        enabledBorder: inputBorder(colorScheme.outline),
        focusedBorder: inputBorder(colorScheme.primary, width: 1.5),
        errorBorder: inputBorder(colorScheme.error),
        focusedErrorBorder: inputBorder(colorScheme.error, width: 1.5),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
    );
  }
}
