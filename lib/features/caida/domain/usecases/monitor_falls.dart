import '../entities/accelerometer_reading.dart';
import '../fall_detector.dart';
import '../repositories/accelerometer_source_selector.dart';

sealed class FallMonitorEvent {
  const FallMonitorEvent(this.reading);
  final AccelerometerReading reading;
}

final class ReadingUpdated extends FallMonitorEvent {
  const ReadingUpdated(super.reading);
}

final class PossibleFallDetected extends FallMonitorEvent {
  const PossibleFallDetected(super.reading);
}

/// Pasa las lecturas de la fuente activa por el detector.
class MonitorFalls {
  MonitorFalls(this._selector, [FallDetector? detector])
    : _detector = detector ?? FallDetector();

  final AccelerometerSourceSelector _selector;
  final FallDetector _detector;

  Stream<FallMonitorEvent> call() {
    ReadingSource? lastSource;
    return _selector.watchReadings().map((reading) {
      // Al cambiar de fuente se reinicia el detector: no se mezclan lecturas.
      if (reading.source != lastSource) {
        _detector.reset();
        lastSource = reading.source;
      }
      return _detector.process(reading)
          ? PossibleFallDetected(reading)
          : ReadingUpdated(reading);
    });
  }

  /// Reinicia el detector, por ejemplo al volver al monitoreo.
  void reset() => _detector.reset();
}
