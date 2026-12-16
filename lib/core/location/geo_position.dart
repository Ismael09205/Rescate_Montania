/// Posición obtenida por el GPS. [recordedAt] está en UTC.
class GeoPosition {
  const GeoPosition({
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.altitudeM,
    this.accuracyM,
  });

  final double latitude;
  final double longitude;
  final double? altitudeM;
  final double? accuracyM;
  final DateTime recordedAt;
}
