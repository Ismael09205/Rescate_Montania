import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/app_role.dart';
import '../domain/app_users.dart';
import '../domain/usecases/enter_role.dart';
import '../domain/usecases/exit_role.dart';
import '../domain/usecases/get_saved_user.dart';
import 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required this._getSavedUser,
    required this._enterRole,
    required this._exitRole,
  }) : super(const SessionLoading());

  final GetSavedUser _getSavedUser;
  final EnterRole _enterRole;
  final ExitRole _exitRole;

  /// Abre la pantalla del rol recordado o, si no hay, la de inicio.
  Future<void> restore() async {
    try {
      final user = await _getSavedUser();
      emit(user == null ? const SessionSignedOut() : SessionActive(user));
    } catch (_) {
      emit(const SessionSignedOut());
    }
  }

  Future<void> enter(AppRole role) async {
    try {
      emit(SessionActive(await _enterRole(role)));
    } catch (_) {
      // Si no se pudo recordar el rol, se entra igual.
      emit(SessionActive(AppUsers.byRole(role)));
    }
  }

  /// Vuelve al inicio aunque falle olvidar el rol: salir nunca se bloquea.
  Future<void> exit() async {
    emit(const SessionSignedOut());
    try {
      await _exitRole();
    } catch (_) {
      // Sin acción: la pantalla de inicio ya está visible.
    }
  }
}
