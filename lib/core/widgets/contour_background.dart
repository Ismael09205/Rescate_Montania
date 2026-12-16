import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// Curvas de nivel estáticas, dibujadas con [CustomPainter].
class ContourBackground extends StatelessWidget {
  const ContourBackground({
    super.key,
    this.child,
    this.color = AppColors.contour,
    this.center = const Alignment(0.6, -0.4),
    this.rings = 14,
  });

  final Widget? child;
  final Color color;
  final Alignment center;
  final int rings;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: ContourPainter(color: color, center: center, rings: rings),
      child: child ?? const SizedBox.expand(),
    );
  }
}

class ContourPainter extends CustomPainter {
  const ContourPainter({
    required this.color,
    required this.center,
    required this.rings,
  });

  final Color color;
  final Alignment center;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final origin = center.alongSize(size);
    final maxRadius = size.longestSide * 0.9;
    const steps = 96;
    for (var ring = 1; ring <= rings; ring++) {
      final base = maxRadius * ring / rings;
      final path = Path();
      for (var i = 0; i <= steps; i++) {
        final a = 2 * math.pi * i / steps;
        // Ondulaciones fijas: el relieve no cambia entre cuadros.
        final wobble =
            1 +
            0.10 * math.sin(3 * a + ring * 0.7) +
            0.06 * math.sin(5 * a - ring * 0.4) +
            0.04 * math.cos(2 * a + ring);
        final p =
            origin + Offset(math.cos(a), math.sin(a) * 0.8) * base * wobble;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), paint);
    }
  }

  @override
  bool shouldRepaint(ContourPainter old) =>
      old.color != color || old.center != center || old.rings != rings;
}
