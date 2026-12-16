import '../entities/accelerometer_reading.dart';

/// Elige entre el sensor real y el simulador. La app siempre inicia con el real.
abstract interface class AccelerometerSourceSelector {
  /// Lecturas de la fuente activa. Falla con [SensorUnavailableException]
  /// si el sensor real no existe o falla.
  Stream<AccelerometerReading> watchReadings();

  /// true: simulador. false: sensor real.
  void useSimulator(bool simulated);

  /// Fija la magnitud que emite el simulador.
  void setSimulatedMagnitude(double magnitude);

  /// Emite la secuencia de lecturas de una caída: reposo, caída libre, golpe y reposo.
  void simulateFall();
}
