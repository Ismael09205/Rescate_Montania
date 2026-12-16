import '../entities/location_access.dart';
import '../repositories/gps_repository.dart';

class RequestLocationAccess {
  const RequestLocationAccess(this._gps);

  final GpsRepository _gps;

  /// Con [ask] en false solo comprueba, sin mostrar el cuadro del permiso.
  Future<LocationAccess> call({bool ask = true}) =>
      _gps.requestAccess(ask: ask);
}
