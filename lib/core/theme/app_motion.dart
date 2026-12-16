import 'package:flutter/widgets.dart';

/// Movimiento de Disenio.md: transiciones de 200 a 300 ms.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 200);
  static const normal = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 300);

  /// Entrada de la pantalla de inicio: un solo momento escalonado.
  static const entrance = Duration(milliseconds: 600);

  static const curve = Curves.easeOutCubic;

  /// Aparece con un leve aumento de tamaño.
  static Widget fadeScale(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(animation),
          child: child,
        ),
      );

  /// Aparece subiendo desde abajo.
  static Widget fadeSlideUp(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );

  /// Duración real: cero si el teléfono tiene las animaciones desactivadas.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
