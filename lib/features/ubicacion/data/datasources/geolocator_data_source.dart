import 'package:geolocator/geolocator.dart';

import '../../../../core/location/geo_position.dart';
import '../../domain/entities/location_access.dart';

/// GPS del teléfono con `geolocator`.
class GeolocatorDataSource {
  Future<LocationAccess> requestAccess({required bool ask}) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (ask && permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine => LocationAccess.denied,
    };
  }

  Stream<GeoPosition> watchPositions() {
    final settings = AndroidSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
      // Lectura fresca cada segundo: la posición guardada nunca tiene más de 1 s.
      intervalDuration: const Duration(seconds: 1),
    );
    return Geolocator.getPositionStream(locationSettings: settings)
        .handleError((Object error) {
          if (error is LocationServiceDisabledException) {
            throw const LocationAccessException(LocationAccess.serviceDisabled);
          }
          if (error is PermissionDeniedException) {
            throw const LocationAccessException(LocationAccess.denied);
          }
          throw error;
        })
        .map(
          (p) => GeoPosition(
            latitude: p.latitude,
            longitude: p.longitude,
            // En Android la altitud 0 con precisión 0 significa "sin dato".
            altitudeM: p.altitudeAccuracy > 0 || p.altitude != 0
                ? p.altitude
                : null,
            accuracyM: p.accuracy,
            recordedAt: p.timestamp.toUtc(),
          ),
        );
  }

  Stream<bool> watchServiceEnabled() => Geolocator.getServiceStatusStream().map(
    (status) => status == ServiceStatus.enabled,
  );

  Future<void> openSettings(LocationAccess access) async {
    if (access == LocationAccess.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
