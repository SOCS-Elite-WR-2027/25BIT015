import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Festivo Material 3 theme — light and dark.
class AppTheme {
  const AppTheme._();

  /// Tamil script falls back to the platform's Noto Sans Tamil on Android.
  /// Listing it explicitly keeps English and Tamil on the same visual rhythm.
  static const List<String> fontFamilyFallback = <String>[
    'Noto Sans Tamil',
    'Noto Sans',
    'Roboto',
  ];

  static TextTheme _withTamilFallback(TextTheme base) {
    TextStyle patch(TextStyle? s) => (s ?? const TextStyle()).copyWith(
          fontFamilyFallback: fontFamilyFallback,
        );
    return base.copyWith(
      displayLarge: patch(base.displayLarge),
      displayMedium: patch(base.displayMedium),
      displaySmall: patch(base.displaySmall),
      headlineLarge: patch(base.headlineLarge),
      headlineMedium: patch(base.headlineMedium),
      headlineSmall: patch(base.headlineSmall),
      titleLarge: patch(base.titleLarge),
      titleMedium: patch(base.titleMedium),
      titleSmall: patch(base.titleSmall),
      bodyLarge: patch(base.bodyLarge),
      bodyMedium: patch(base.bodyMedium),
      bodySmall: patch(base.bodySmall),
      labelLarge: patch(base.labelLarge),
      labelMedium: patch(base.labelMedium),
      labelSmall: patch(base.labelSmall),
    );
  }

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: isDark ? AppColors.darkPrimary : AppColors.primary,
      brightness: brightness,
      primary: isDark ? AppColors.darkPrimary : AppColors.primary,
      secondary: isDark ? AppColors.darkSecondary : AppColors.secondary,
      surface: isDark ? AppColors.darkSurface : AppColors.surface,
      error: AppColors.error,
    ).copyWith(
      onPrimary: Colors.white,
      onSecondary: isDark ? const Color(0xFF2A211F) : Colors.white,
      surfaceContainerLowest:
          isDark ? AppColors.darkBackground : AppColors.surface,
      surfaceContainerLow:
          isDark ? AppColors.darkSurface : const Color(0xFFFFFDFA),
      surfaceContainer:
          isDark ? AppColors.darkSurfaceHigh : const Color(0xFFFFF6EA),
      outline: isDark ? AppColors.darkBorder : AppColors.border,
    );

    final Color bg = isDark ? AppColors.darkBackground : AppColors.background;
    final Color textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final Color textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final Color border = isDark ? AppColors.darkBorder : AppColors.border;

    final TextTheme baseText = isDark
        ? Typography.material2021(platform: TargetPlatform.android).white
        : Typography.material2021(platform: TargetPlatform.android).black;

    final TextTheme textTheme = _withTamilFallback(
      baseText.copyWith(
        displayLarge: baseText.displayLarge?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineMedium: baseText.headlineMedium?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: baseText.headlineSmall?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: baseText.titleSmall?.copyWith(color: textPrimary),
        bodyLarge: baseText.bodyLarge?.copyWith(
          color: textPrimary,
          height: 1.5,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: textPrimary,
          height: 1.5,
        ),
        bodySmall: baseText.bodySmall?.copyWith(
          color: textSecondary,
          height: 1.4,
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
        labelMedium: baseText.labelMedium?.copyWith(color: textSecondary),
        labelSmall: baseText.labelSmall?.copyWith(color: textSecondary),
      ),
    );

    final ThemeData theme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
    );

    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkSurfaceHigh : AppColors.surface,
        hintStyle: TextStyle(color: textSecondary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          textStyle: textTheme.labelLarge?.copyWith(
            color: Colors.white,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: scheme.primary, width: 1.4),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.darkSurfaceHigh : AppColors.primary,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      chipTheme: theme.chipTheme.copyWith(
        backgroundColor: isDark ? AppColors.darkSurfaceHigh : AppColors.surface,
        side: BorderSide(color: border),
        labelStyle: textTheme.labelMedium?.copyWith(color: textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        indicatorColor:
            isDark ? AppColors.darkPrimary.withValues(alpha: 0.35) : AppColors.primary.withValues(alpha: 0.12),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : textSecondary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: border,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll<Color>(Colors.white),
        side: BorderSide(color: border, width: 1.4),
      ),
    );
  }
}
