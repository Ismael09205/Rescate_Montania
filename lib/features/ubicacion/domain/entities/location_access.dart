/// Estado del acceso a la ubicación del teléfono.
enum LocationAccess { granted, denied, deniedForever, serviceDisabled }

/// Se perdió el acceso a la ubicación mientras se seguía la posición.
class LocationAccessException implements Exception {
  const LocationAccessException(this.access);

  final LocationAccess access;
}
