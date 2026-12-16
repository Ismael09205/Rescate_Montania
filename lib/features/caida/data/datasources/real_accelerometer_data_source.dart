import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/fall_constants.dart';

/// Acelerómetro real, con gravedad (`accelerometerEventStream`).
class RealAccelerometerDataSource {
  Stream<AccelerometerReading> watchReadings() =>
      accelerometerEventStream(samplingPeriod: sensorSamplingPeriod)
          .handleError((Object _) => throw const SensorUnavailableException())
          .map(
            (e) => AccelerometerReading(
              x: e.x,
              y: e.y,
              z: e.z,
              timestamp: e.timestamp.toUtc(),
              source: ReadingSource.real,
            ),
          );
}
