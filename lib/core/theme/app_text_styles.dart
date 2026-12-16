import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Tipografía de Disenio.md (Roboto, la fuente de Android).
abstract final class AppTextStyles {
  static const _tabular = [FontFeature.tabularFigures()];

  /// Número de la cuenta regresiva.
  static const countdown = TextStyle(
    fontSize: 120,
    fontWeight: FontWeight.w800,
    height: 1,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  /// Lectura del sensor, temperatura y viento.
  static const metric = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w700,
    height: 1,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  /// Unidad junto a un número grande: más pequeña y en gris.
  static const unit = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const title = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const button = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);

  static const body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    fontFeatures: _tabular,
  );
}
