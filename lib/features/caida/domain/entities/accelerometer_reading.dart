import 'dart:math' as math;

enum ReadingSource { real, simulated }

/// Lectura del acelerómetro, con gravedad, en m/s². [timestamp] está en UTC.
class AccelerometerReading {
  const AccelerometerReading({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
    required this.source,
  });

  final double x;
  final double y;
  final double z;
  final DateTime timestamp;
  final ReadingSource source;

  /// Magnitud, independiente de la orientación del teléfono.
  double get magnitude => math.sqrt(x * x + y * y + z * z);
}

/// El acelerómetro no existe o falló.
class SensorUnavailableException implements Exception {
  const SensorUnavailableException();
}
