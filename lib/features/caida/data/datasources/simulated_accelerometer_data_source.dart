import 'dart:async';
import 'dart:collection';

import '../../../../core/time/clock.dart';
import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/fall_constants.dart';

/// Simulador del acelerómetro. Emite lecturas continuas con la magnitud del
/// control deslizante en `z`, y `x` e `y` en 0.
class SimulatedAccelerometerDataSource {
  SimulatedAccelerometerDataSource(this._clock);

  final Clock _clock;
  double _magnitude = simulatorRestMagnitude;
  final Queue<double> _sequence = Queue<double>();

  double get magnitude => _magnitude;

  void setMagnitude(double value) =>
      _magnitude = value.clamp(simulatorMinMagnitude, simulatorMaxMagnitude);

  /// Reposo, caída libre, golpe y reposo, calculados a partir de las
  /// constantes del detector. Las lecturas pasan por el detector como las reales.
  void simulateFall() {
    int ticks(Duration d) =>
        (d.inMicroseconds / sensorSamplingPeriod.inMicroseconds).ceil();

    const restDuration = Duration(milliseconds: 200);
    final freeFallDuration = freeFallMinDuration * 2;
    const impactDuration = Duration(milliseconds: 60);
    const freeFallValue = freeFallThreshold / 3;
    const impactValue = (impactThreshold + simulatorMaxMagnitude) / 2;

    _sequence
      ..clear()
      ..addAll(List.filled(ticks(restDuration), simulatorRestMagnitude))
      ..addAll(List.filled(ticks(freeFallDuration), freeFallValue))
      ..addAll(List.filled(ticks(impactDuration), impactValue))
      ..addAll(List.filled(ticks(restDuration), simulatorRestMagnitude));
  }

  Stream<AccelerometerReading> watchReadings() {
    Timer? timer;
    late final StreamController<AccelerometerReading> controller;
    controller = StreamController<AccelerometerReading>(
      onListen: () {
        timer = Timer.periodic(sensorSamplingPeriod, (_) {
          // Al terminar la secuencia vuelve al valor del control deslizante.
          final value = _sequence.isEmpty
              ? _magnitude
              : _sequence.removeFirst();
          controller.add(
            AccelerometerReading(
              x: 0,
              y: 0,
              z: value,
              timestamp: _clock.nowUtc(),
              source: ReadingSource.simulated,
            ),
          );
        });
      },
      onCancel: () {
        timer?.cancel();
        _sequence.clear();
      },
    );
    return controller.stream;
  }
}
