import '../../../../core/location/geo_position.dart';
import '../../domain/entities/fall_report.dart';

abstract final class FallReportModel {
  /// Fila de la tabla `fall_events`; también se usa en la cola local.
  static Map<String, Object?> toRow(FallReport r) => {
    'id': r.id,
    'climber_id': r.climberId,
    'outcome': r.outcome.name,
    'is_simulated': r.isSimulated,
    'detected_at': r.detectedAt.toUtc().toIso8601String(),
    'resolved_at': r.resolvedAt.toUtc().toIso8601String(),
    'latitude': r.position?.latitude,
    'longitude': r.position?.longitude,
    'position_recorded_at': r.position?.recordedAt.toUtc().toIso8601String(),
  };

  static FallReport fromRow(Map<String, dynamic> row) {
    final latitude = (row['latitude'] as num?)?.toDouble();
    final longitude = (row['longitude'] as num?)?.toDouble();
    final positionAt = row['position_recorded_at'] as String?;
    final simulated = row['is_simulated'];
    return FallReport(
      id: row['id'] as String,
      climberId: row['climber_id'] as String,
      outcome: FallOutcome.values.byName(row['outcome'] as String),
      // En SQLite el booleano se guarda como 0 o 1.
      isSimulated: simulated == true || simulated == 1,
      detectedAt: DateTime.parse(row['detected_at'] as String).toUtc(),
      resolvedAt: DateTime.parse(row['resolved_at'] as String).toUtc(),
      position: latitude == null || longitude == null || positionAt == null
          ? null
          : GeoPosition(
              latitude: latitude,
              longitude: longitude,
              recordedAt: DateTime.parse(positionAt).toUtc(),
            ),
    );
  }
}
