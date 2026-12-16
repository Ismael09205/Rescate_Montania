import '../repositories/gps_repository.dart';

class WatchGpsService {
  const WatchGpsService(this._gps);

  final GpsRepository _gps;

  Stream<bool> call() => _gps.watchServiceEnabled();
}
