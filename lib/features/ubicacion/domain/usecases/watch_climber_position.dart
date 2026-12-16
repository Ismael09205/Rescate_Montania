import '../entities/climber_position.dart';
import '../repositories/position_repository.dart';

class WatchClimberPosition {
  const WatchClimberPosition(this._repository, {required this.climberId});

  final PositionRepository _repository;
  final String climberId;

  Stream<ClimberPosition?> call() => _repository.watchLatest(climberId);
}
