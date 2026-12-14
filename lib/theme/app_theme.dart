import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Merakit ThemeData terang dan gelap dari token warna, teks, dan spacing.
/// MaterialApp di main.dart memakai AppTheme.light dan AppTheme.dark.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
        brightness: Brightness.light,
        background: AppColors.ivory,
        surface: AppColors.ivory,
        text: AppColors.charcoal,
        accent: AppColors.racingRed,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        background: AppColors.charcoal,
        surface: AppColors.darkSurface,
        text: AppColors.ivory,
        accent: AppColors.redOnDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color text,
    required Color accent,
  }) {
    const sharpCorners = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSmall)),
    );
    final divider = text.withValues(alpha: 0.15);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: AppColors.ivory,
      secondary: AppColors.oliveInk,
      onSecondary: AppColors.ivory,
      error: accent,
      onError: AppColors.ivory,
      surface: surface,
      onSurface: text,
      outline: divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: AppTextStyles.textTheme(text),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.title.copyWith(color: text, fontSize: 22),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: AppColors.ivory,
          minimumSize: const Size.fromHeight(52),
          shape: sharpCorners,
          textStyle: AppTextStyles.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          minimumSize: const Size(0, 48),
          side: BorderSide(color: text, width: 1.5),
          shape: sharpCorners,
          textStyle: AppTextStyles.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: accent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: AppTextStyles.meta.copyWith(
          color: brightness == Brightness.light ? AppColors.oliveInk : text,
        ),
        floatingLabelStyle: AppTextStyles.meta.copyWith(color: text),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: text, width: 1.5),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: text, width: 2),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: accent, width: 2),
        ),
        errorStyle: AppTextStyles.bodySmall.copyWith(color: accent),
      ),
      chipTheme: ChipThemeData(
        shape: sharpCorners,
        side: BorderSide(color: text),
        backgroundColor: Colors.transparent,
        selectedColor: AppColors.oliveInk,
        labelStyle: AppTextStyles.meta.copyWith(color: text),
        secondaryLabelStyle: AppTextStyles.meta.copyWith(color: AppColors.ivory),
        showCheckmark: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.charcoal,
        contentTextStyle: AppTextStyles.body.copyWith(color: AppColors.ivory),
        actionTextColor: AppColors.ivory,
        shape: sharpCorners,
        behavior: SnackBarBehavior.floating,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        elevation: 0,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(
          AppTextStyles.bodySmall.copyWith(color: text),
        ),
      ),
    );
  }
}
