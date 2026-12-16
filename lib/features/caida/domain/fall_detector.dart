import 'entities/accelerometer_reading.dart';
import 'fall_constants.dart';

/// Reconoce una posible caída: caída libre sostenida seguida de un golpe.
/// Mide los tiempos con la hora de las lecturas, no con la hora del sistema.
class FallDetector {
  DateTime? _freeFallStart;
  DateTime? _freeFallEnd;

  /// Procesa una lectura. Devuelve true si completa una posible caída.
  bool process(AccelerometerReading reading) {
    final magnitude = reading.magnitude;
    final t = reading.timestamp;

    if (magnitude < freeFallThreshold) {
      _freeFallStart ??= t;
      return false;
    }

    final start = _freeFallStart;
    if (start != null) {
      _freeFallStart = null;
      if (t.difference(start) >= freeFallMinDuration) _freeFallEnd = t;
    }

    final end = _freeFallEnd;
    if (end == null) return false;
    if (t.difference(end) > impactMaxDelay) {
      _freeFallEnd = null;
      return false;
    }
    if (magnitude > impactThreshold) {
      reset();
      return true;
    }
    return false;
  }

  void reset() {
    _freeFallStart = null;
    _freeFallEnd = null;
  }
}
