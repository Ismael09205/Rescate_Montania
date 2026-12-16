import '../app_user.dart';
import '../app_users.dart';
import '../session_repository.dart';

/// Devuelve el usuario del rol recordado, o null si no hay rol guardado.
class GetSavedUser {
  const GetSavedUser(this._repository);

  final SessionRepository _repository;

  Future<AppUser?> call() async {
    final role = await _repository.loadRole();
    return role == null ? null : AppUsers.byRole(role);
  }
}
