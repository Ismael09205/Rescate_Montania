import '../../../../core/location/geo_position.dart';

enum FallOutcome { dismissed, alerted }

/// Evento de caída al terminar la cuenta regresiva. Todas las horas en UTC.
class FallReport {
  const FallReport({
    required this.id,
    required this.climberId,
    required this.outcome,
    required this.isSimulated,
    required this.detectedAt,
    required this.resolvedAt,
    this.position,
  });

  final String id;
  final String climberId;
  final FallOutcome outcome;
  final bool isSimulated;
  final DateTime detectedAt;
  final DateTime resolvedAt;

  /// Última posición conocida; null si no había.
  final GeoPosition? position;
}
