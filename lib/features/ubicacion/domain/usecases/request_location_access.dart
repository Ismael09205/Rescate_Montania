import '../entities/location_access.dart';
import '../repositories/gps_repository.dart';

class RequestLocationAccess {
  const RequestLocationAccess(this._gps);

  final GpsRepository _gps;

  Future<LocationAccess> call() => _gps.requestAccess();
}
