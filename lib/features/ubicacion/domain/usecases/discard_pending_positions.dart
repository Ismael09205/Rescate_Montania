import '../../../../core/session/domain/role_exit_task.dart';
import '../repositories/position_repository.dart';

/// Al salir del rol, las posiciones pendientes se descartan.
class DiscardPendingPositions implements RoleExitTask {
  const DiscardPendingPositions(this._repository);

  final PositionRepository _repository;

  @override
  Future<void> run() => _repository.discardPending();
}
