import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text_styles.dart';

/// Tema oscuro de instrumento de montaña. No hay modo claro.
abstract final class AppTheme {
  static final _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.control),
  );

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      secondary: AppColors.accent,
      onSecondary: AppColors.onAccent,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
      onError: AppColors.onAccent,
    ),
    textTheme: const TextTheme(
      headlineSmall: AppTextStyles.title,
      titleMedium: AppTextStyles.button,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      labelMedium: AppTextStyles.label,
      bodySmall: AppTextStyles.label,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        disabledBackgroundColor: AppColors.surfaceHigh,
        disabledForegroundColor: AppColors.textSecondary,
        minimumSize: const Size(AppSize.minTouch, AppSize.buttonHeight),
        textStyle: AppTextStyles.button,
        shape: _controlShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        disabledForegroundColor: AppColors.textSecondary,
        minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
        textStyle: AppTextStyles.button,
        shape: _controlShape,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.onAccent
            : AppColors.textSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.warning
            : AppColors.surfaceHigh,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.warning
            : AppColors.textSecondary.withValues(alpha: 0.5),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.warning,
      thumbColor: AppColors.warning,
      inactiveTrackColor: AppColors.surfaceHigh,
      disabledActiveTrackColor: AppColors.surfaceHigh,
      disabledThumbColor: AppColors.textSecondary,
      disabledInactiveTrackColor: AppColors.surfaceHigh,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.m,
        vertical: AppSpace.m,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: BorderSide.none,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
    ),
    dividerColor: AppColors.surfaceHigh,
  );
}
