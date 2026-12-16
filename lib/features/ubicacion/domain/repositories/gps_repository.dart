import '../../../../core/location/geo_position.dart';
import '../entities/location_access.dart';

/// GPS del teléfono.
abstract interface class GpsRepository {
  /// Comprueba el GPS y el permiso. Si [ask] es true y falta el permiso,
  /// muestra el cuadro de Android para pedirlo.
  Future<LocationAccess> requestAccess({required bool ask});

  /// Posiciones del GPS. Falla con [LocationAccessException] si se pierde el acceso.
  Stream<GeoPosition> watchPositions();

  /// true cuando el GPS se enciende, false cuando se apaga.
  Stream<bool> watchServiceEnabled();

  /// Abre los ajustes adecuados para resolver [access].
  Future<void> openSettings(LocationAccess access);
}
