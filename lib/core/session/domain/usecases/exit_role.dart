import '../role_exit_task.dart';
import '../session_repository.dart';

/// Sale del rol: ejecuta las tareas de salida y olvida el rol recordado.
class ExitRole {
  const ExitRole(this._repository, {this._exitTasks = const []});

  final SessionRepository _repository;
  final List<RoleExitTask> _exitTasks;

  Future<void> call() async {
    for (final task in _exitTasks) {
      try {
        await task.run();
      } catch (_) {
        // Una tarea que falla no impide salir.
      }
    }
    await _repository.clearRole();
  }
}
