import 'app_role.dart';

/// Guarda en el teléfono el rol elegido, para recordarlo al volver a abrir la app.
abstract interface class SessionRepository {
  Future<AppRole?> loadRole();

  Future<void> saveRole(AppRole role);

  Future<void> clearRole();
}
