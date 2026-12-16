import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Volcán nevado en capas, cruzado por curvas de nivel verdes.
///
/// Las proporciones salen del ancho, no del alto: el volcán no se estira en
/// teléfonos altos. Se apoya en el borde inferior y se funde con el fondo.
class VolcanoPainter extends CustomPainter {
  const VolcanoPainter({this.progress = 1});

  /// 0 a 1: aparición de las curvas de nivel al abrir la pantalla.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Unidad de medida: el volcán cabe siempre en el área disponible.
    final s = math.min(w * 1.25, h * 1.4);
    final cx = w / 2;
    final base = h;

    _paintGlow(canvas, cx, base - s * 0.6, s);
    _paintRidges(canvas, w, base, s);
    _paintCone(canvas, cx, base, s);
    _paintForeground(canvas, w, base, s);
    _paintFade(canvas, size);
  }

  /// Halo verde muy tenue detrás de la cumbre: separa el volcán del fondo.
  void _paintGlow(Canvas canvas, double cx, double cy, double s) {
    final center = Offset(cx, cy);
    final radius = s * 0.75;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.12),
            AppColors.accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  /// Cordilleras de fondo, en dos capas.
  void _paintRidges(Canvas canvas, double w, double base, double s) {
    Path ridge(List<double> heights, double baseline) {
      final path = Path()..moveTo(0, base);
      for (var i = 0; i < heights.length; i++) {
        final x = w * i / (heights.length - 1);
        path.lineTo(x, baseline - heights[i] * s);
      }
      return path
        ..lineTo(w, base)
        ..close();
    }

    canvas
      ..drawPath(
        ridge(const [
          0.16,
          0.24,
          0.19,
          0.28,
          0.2,
          0.15,
          0.22,
          0.3,
          0.21,
          0.17,
        ], base - s * 0.12),
        Paint()..color = AppColors.surface.withValues(alpha: 0.55),
      )
      ..drawPath(
        ridge(const [
          0.1,
          0.15,
          0.11,
          0.08,
          0.12,
          0.09,
          0.14,
          0.1,
        ], base - s * 0.06),
        Paint()..color = AppColors.surface,
      );
  }

  /// Cono simétrico de laderas cóncavas, con glaciar y ladera en sombra.
  void _paintCone(Canvas canvas, double cx, double base, double s) {
    final top = base - s * 0.58;
    final crater = s * 0.055;
    final halfBase = s * 0.66;

    final cone = Path()
      ..moveTo(cx - halfBase, base)
      ..quadraticBezierTo(cx - s * 0.2, base - s * 0.2, cx - crater, top)
      ..lineTo(cx + crater, top)
      ..quadraticBezierTo(cx + s * 0.2, base - s * 0.2, cx + halfBase, base)
      ..close();
    canvas.drawPath(cone, Paint()..color = AppColors.surfaceHigh);

    canvas
      ..save()
      ..clipPath(cone);

    // Glaciar: cubre la cumbre y baja en lenguas de distinto largo.
    final snowLine = top + s * 0.17;
    final snow = Path()..moveTo(cx - s, top - s * 0.05);
    snow.lineTo(cx + s, top - s * 0.05);
    const tongues = 18;
    for (var i = tongues; i >= 0; i--) {
      final t = i / tongues;
      final x = cx - s * 0.32 + t * s * 0.64;
      final tongue =
          (math.sin(i * 1.7) * 0.5 + 0.5) * s * 0.05 +
          (i.isEven ? s * 0.012 : 0);
      snow.lineTo(x, snowLine + tongue);
    }
    snow.close();
    canvas.drawPath(
      snow,
      Paint()..color = AppColors.textPrimary.withValues(alpha: 0.94),
    );

    // Ladera derecha en sombra: también oscurece la nieve de ese lado.
    final shade = Path()
      ..moveTo(cx + crater * 0.2, top)
      ..quadraticBezierTo(cx + s * 0.06, base - s * 0.25, cx + s * 0.16, base)
      ..lineTo(cx + s, base)
      ..lineTo(cx + s, top)
      ..close();
    canvas
      ..drawPath(
        shade,
        Paint()..color = AppColors.background.withValues(alpha: 0.38),
      )
      ..restore();
  }

  /// Colinas cercanas con curvas de nivel verdes que siguen el relieve.
  void _paintForeground(Canvas canvas, double w, double base, double s) {
    double hill(double x) {
      final t = x / w;
      return base -
          s * 0.17 -
          math.sin(t * math.pi * 1.6 + 0.4) * s * 0.035 -
          math.sin(t * math.pi * 3.4) * s * 0.015;
    }

    final hills = Path()..moveTo(0, base);
    for (var x = 0.0; x <= w; x += 4) {
      hills.lineTo(x, hill(x));
    }
    hills
      ..lineTo(w, base)
      ..close();
    canvas
      ..drawPath(hills, Paint()..color = AppColors.background)
      ..save()
      ..clipPath(hills);

    const lines = 7;
    final visible = (progress * lines).clamp(0, lines);
    for (var i = 0; i < lines; i++) {
      final appear = (visible - i).clamp(0.0, 1.0);
      if (appear == 0) continue;
      final offset = s * (0.012 + i * 0.024);
      final line = Path();
      for (var x = 0.0; x <= w * appear; x += 4) {
        final y =
            hill(x) + offset + math.sin(x / w * math.pi * 5 + i) * s * 0.004;
        x == 0 ? line.moveTo(x, y) : line.lineTo(x, y);
      }
      final alpha = 0.85 - i * 0.1;
      canvas
        ..drawPath(
          line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..color = AppColors.accent.withValues(alpha: alpha * 0.25)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        )
        ..drawPath(
          line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = AppColors.accent.withValues(alpha: alpha),
        );
    }
    canvas.restore();
  }

  /// El borde inferior se funde con el fondo, donde empiezan las tarjetas.
  void _paintFade(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      0,
      size.height * 0.82,
      size.width,
      size.height * 0.18,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background.withValues(alpha: 0),
            AppColors.background,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(VolcanoPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
