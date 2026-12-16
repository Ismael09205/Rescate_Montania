import '../domain/app_user.dart';

sealed class SessionState {
  const SessionState();
}

/// Leyendo el rol recordado al abrir la app.
final class SessionLoading extends SessionState {
  const SessionLoading();
}

/// Sin rol: se muestra la pantalla de inicio.
final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

/// Dentro de la pantalla de un rol.
final class SessionActive extends SessionState {
  const SessionActive(this.user);

  final AppUser user;
}
