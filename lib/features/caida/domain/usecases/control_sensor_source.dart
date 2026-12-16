import '../repositories/accelerometer_source_selector.dart';

/// Interruptor, control deslizante y botón "Simular caída".
class ControlSensorSource {
  const ControlSensorSource(this._selector);

  final AccelerometerSourceSelector _selector;

  void useSimulator(bool simulated) => _selector.useSimulator(simulated);

  void setSimulatedMagnitude(double magnitude) =>
      _selector.setSimulatedMagnitude(magnitude);

  void simulateFall() => _selector.simulateFall();
}
