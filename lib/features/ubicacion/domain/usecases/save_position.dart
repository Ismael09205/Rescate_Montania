import '../../../../core/ids/id_generator.dart';
import '../../../../core/location/geo_position.dart';
import '../entities/climber_position.dart';
import '../repositories/position_repository.dart';

/// Guarda una posición con un ID generado en el teléfono.
class SavePosition {
  const SavePosition(this._repository, this._ids, {required this.climberId});

  final PositionRepository _repository;
  final IdGenerator _ids;
  final String climberId;

  Future<void> call(GeoPosition position) => _repository.save(
    ClimberPosition(id: _ids.newId(), climberId: climberId, position: position),
  );
}
