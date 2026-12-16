/// Tarea que se ejecuta al salir del rol, por ejemplo descartar posiciones pendientes.
abstract interface class RoleExitTask {
  Future<void> run();
}
