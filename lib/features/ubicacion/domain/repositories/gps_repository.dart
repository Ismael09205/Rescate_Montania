import '../../../../core/location/geo_position.dart';
import '../entities/location_access.dart';

/// GPS del teléfono.
abstract interface class GpsRepository {
  /// Comprueba el GPS y pide el permiso si hace falta.
  Future<LocationAccess> requestAccess();

  /// Posiciones del GPS. Falla con [LocationAccessException] si se pierde el acceso.
  Stream<GeoPosition> watchPositions();

  /// true cuando el GPS se enciende, false cuando se apaga.
  Stream<bool> watchServiceEnabled();

  /// Abre los ajustes adecuados para resolver [access].
  Future<void> openSettings(LocationAccess access);
}
