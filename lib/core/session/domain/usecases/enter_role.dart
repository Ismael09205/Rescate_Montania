import '../app_role.dart';
import '../app_user.dart';
import '../app_users.dart';
import '../session_repository.dart';

/// Entra con un rol y lo recuerda hasta que el usuario presione "Salir".
class EnterRole {
  const EnterRole(this._repository);

  final SessionRepository _repository;

  Future<AppUser> call(AppRole role) async {
    await _repository.saveRole(role);
    return AppUsers.byRole(role);
  }
}
