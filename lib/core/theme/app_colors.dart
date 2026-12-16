import 'package:flutter/painting.dart';

/// Paleta de Disenio.md. Verde, ámbar y rojo tienen significado: no son decoración.
abstract final class AppColors {
  static const background = Color(0xFF1C1C1C);
  static const surface = Color(0xFF2A2A2A);
  static const surfaceHigh = Color(0xFF363636);
  static const forest = Color(0xFF17301F);

  /// Acción principal, marcador y sensor real.
  static const accent = Color(0xFF3DFF6E);
  static const onAccent = Color(0xFF101410);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB3B8B3);

  /// Curvas de nivel decorativas: blanco al 8 %.
  static const contour = Color(0x14FFFFFF);

  /// Solo cuenta regresiva y modo simulado.
  static const warning = Color(0xFFFFB020);
  static const warningSurface = Color(0xFF33240A);

  /// Solo alerta de caída y errores.
  static const danger = Color(0xFFFF5A52);
  static const dangerSurface = Color(0xFF3A1715);
}
