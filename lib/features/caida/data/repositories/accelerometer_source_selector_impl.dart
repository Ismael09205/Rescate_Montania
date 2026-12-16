import 'dart:async';

import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/repositories/accelerometer_source_selector.dart';
import '../datasources/real_accelerometer_data_source.dart';
import '../datasources/simulated_accelerometer_data_source.dart';

/// Decide qué fuente está activa. Inicia siempre con el sensor real y no
/// recuerda el modo simulado al cerrar la app.
class AccelerometerSourceSelectorImpl implements AccelerometerSourceSelector {
  AccelerometerSourceSelectorImpl(this._real, this._simulated);

  final RealAccelerometerDataSource _real;
  final SimulatedAccelerometerDataSource _simulated;

  bool _useSimulator = false;
  StreamController<AccelerometerReading>? _output;
  StreamSubscription<AccelerometerReading>? _active;

  @override
  Stream<AccelerometerReading> watchReadings() {
    late final StreamController<AccelerometerReading> controller;
    controller = StreamController<AccelerometerReading>(
      onListen: () {
        _output = controller;
        _subscribe();
      },
      onCancel: () async {
        await _active?.cancel();
        _active = null;
        if (identical(_output, controller)) _output = null;
      },
    );
    return controller.stream;
  }

  void _subscribe() {
    final output = _output;
    if (output == null) return;
    _active?.cancel();
    final source = _useSimulator
        ? _simulated.watchReadings()
        : _real.watchReadings();
    _active = source.listen(output.add, onError: output.addError);
  }

  @override
  void useSimulator(bool simulated) {
    if (simulated == _useSimulator) return;
    _useSimulator = simulated;
    _subscribe();
  }

  @override
  void setSimulatedMagnitude(double magnitude) =>
      _simulated.setMagnitude(magnitude);

  @override
  void simulateFall() {
    if (_useSimulator) _simulated.simulateFall();
  }
}
