import '../../../../core/location/geo_position.dart';

/// Posición del andinista guardada o por guardar en el servidor.
class ClimberPosition {
  const ClimberPosition({
    required this.id,
    required this.climberId,
    required this.position,
  });

  final String id;
  final String climberId;
  final GeoPosition position;
}
