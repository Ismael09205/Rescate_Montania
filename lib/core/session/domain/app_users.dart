import 'app_role.dart';
import 'app_user.dart';

/// Usuarios quemados (docs/STACK.md, sección 4). No hay registro ni contraseñas.
abstract final class AppUsers {
  static const climber = AppUser(
    id: 'climber-1',
    role: AppRole.climber,
    displayName: 'Andinista',
  );

  static const rescuer = AppUser(
    id: 'rescuer-1',
    role: AppRole.rescuer,
    displayName: 'Rescatista',
  );

  static AppUser byRole(AppRole role) => switch (role) {
    AppRole.climber => climber,
    AppRole.rescuer => rescuer,
  };
}
