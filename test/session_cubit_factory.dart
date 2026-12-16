import 'package:rescate_montania/core/session/domain/role_exit_task.dart';
import 'package:rescate_montania/core/session/domain/session_repository.dart';
import 'package:rescate_montania/core/session/domain/usecases/enter_role.dart';
import 'package:rescate_montania/core/session/domain/usecases/exit_role.dart';
import 'package:rescate_montania/core/session/domain/usecases/get_saved_user.dart';
import 'package:rescate_montania/core/session/presentation/session_cubit.dart';

SessionCubit buildSessionCubit(
  SessionRepository repository, {
  List<RoleExitTask> exitTasks = const [],
}) => SessionCubit(
  getSavedUser: GetSavedUser(repository),
  enterRole: EnterRole(repository),
  exitRole: ExitRole(repository, exitTasks: exitTasks),
);
