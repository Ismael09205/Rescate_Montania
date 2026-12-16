import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/fall_constants.dart';
import '../bloc/fall_bloc.dart';

/// Onda en vivo, tipo sismógrafo, con los últimos segundos de lecturas.
/// Solo dibuja las lecturas que ya llegan al BLoC; no lee el sensor.
class SeismographWave extends StatefulWidget {
  const SeismographWave({super.key, required this.color});

  final Color color;

  @override
  State<SeismographWave> createState() => _SeismographWaveState();
}

class _SeismographWaveState extends State<SeismographWave> {
  /// Unos 4 segundos de lecturas a 50 por segundo.
  static final _capacity =
      const Duration(seconds: 4).inMilliseconds ~/
      sensorSamplingPeriod.inMilliseconds;

  final _samples = _SampleBuffer(_capacity);

  @override
  void dispose() {
    _samples.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FallBloc, FallState>(
      listenWhen: (previous, current) =>
          !identical(previous.reading, current.reading) &&
          current.reading != null,
      listener: (_, state) => _samples.add(state.reading!),
      child: RepaintBoundary(
        child: SizedBox(
          height: AppSize.waveHeight,
          width: double.infinity,
          child: CustomPaint(painter: _WavePainter(_samples, widget.color)),
        ),
      ),
    );
  }
}

class _SampleBuffer extends ChangeNotifier {
  _SampleBuffer(this.capacity);

  final int capacity;
  final ListQueue<double> values = ListQueue<double>();

  void add(AccelerometerReading reading) {
    values.addLast(reading.magnitude);
    while (values.length > capacity) {
      values.removeFirst();
    }
    notifyListeners();
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.samples, this.color) : super(repaint: samples);

  final _SampleBuffer samples;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    double yFor(double magnitude) =>
        size.height -
        (magnitude / simulatorMaxMagnitude).clamp(0.0, 1.0) * size.height;

    // Cuadrícula tenue y la línea de reposo (la gravedad).
    final grid = Paint()
      ..color = AppColors.contour
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final rest = yFor(simulatorRestMagnitude);
    canvas.drawLine(
      Offset(0, rest),
      Offset(size.width, rest),
      grid..color = color.withValues(alpha: 0.18),
    );

    final values = samples.values;
    if (values.length < 2) return;
    final step = size.width / (samples.capacity - 1);
    final startX = size.width - (values.length - 1) * step;
    final path = Path();
    var i = 0;
    for (final value in values) {
      final p = Offset(startX + i * step, yFor(value));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      i++;
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => oldDelegate.color != color;
}
