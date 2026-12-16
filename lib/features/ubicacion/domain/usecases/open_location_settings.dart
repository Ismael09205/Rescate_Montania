import '../entities/location_access.dart';
import '../repositories/gps_repository.dart';

class OpenLocationSettings {
  const OpenLocationSettings(this._gps);

  final GpsRepository _gps;

  Future<void> call(LocationAccess access) => _gps.openSettings(access);
}
