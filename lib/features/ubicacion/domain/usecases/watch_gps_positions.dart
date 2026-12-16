import '../../../../core/location/geo_position.dart';
import '../../../../core/location/last_known_position.dart';
import '../repositories/gps_repository.dart';

/// Posiciones del GPS. Cada una queda como última posición conocida.
class WatchGpsPositions {
  const WatchGpsPositions(this._gps, this._lastKnownPosition);

  final GpsRepository _gps;
  final LastKnownPosition _lastKnownPosition;

  Stream<GeoPosition> call() => _gps.watchPositions().map((position) {
    _lastKnownPosition.update(position);
    return position;
  });
}
