import '../../../../core/location/geo_position.dart';
import '../../domain/entities/climber_position.dart';

/// Conversión entre [ClimberPosition] y las filas de Supabase y SQLite.
abstract final class PositionModel {
  static Map<String, Object?> toRow(ClimberPosition p) => {
    'id': p.id,
    'climber_id': p.climberId,
    'latitude': p.position.latitude,
    'longitude': p.position.longitude,
    'altitude_m': p.position.altitudeM,
    'accuracy_m': p.position.accuracyM,
    'recorded_at': p.position.recordedAt.toUtc().toIso8601String(),
  };

  static ClimberPosition fromRow(Map<String, dynamic> row) => ClimberPosition(
    id: row['id'] as String,
    climberId: row['climber_id'] as String,
    position: GeoPosition(
      latitude: (row['latitude'] as num).toDouble(),
      longitude: (row['longitude'] as num).toDouble(),
      altitudeM: (row['altitude_m'] as num?)?.toDouble(),
      accuracyM: (row['accuracy_m'] as num?)?.toDouble(),
      recordedAt: DateTime.parse(row['recorded_at'] as String).toUtc(),
    ),
  );
}
