import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/core/session/domain/app_role.dart';
import 'package:rescate_montania/core/session/domain/role_exit_task.dart';
import 'package:rescate_montania/core/session/presentation/session_state.dart';

import '../../fake_session_repository.dart';
import '../../session_cubit_factory.dart';

class _CountingTask implements RoleExitTask {
  int runs = 0;

  @override
  Future<void> run() async => runs++;
}

void main() {
  test('sin rol guardado, abre la pantalla de inicio', () async {
    final cubit = buildSessionCubit(FakeSessionRepository());
    await cubit.restore();
    expect(cubit.state, isA<SessionSignedOut>());
  });

  test('con rol guardado, abre la pantalla de ese rol', () async {
    final cubit = buildSessionCubit(FakeSessionRepository(AppRole.climber));
    await cubit.restore();
    expect((cubit.state as SessionActive).user.id, 'climber-1');
  });

  test(
    'entrar recuerda el rol; salir lo olvida y descarta pendientes',
    () async {
      final repository = FakeSessionRepository();
      final discard = _CountingTask();
      final cubit = buildSessionCubit(repository, exitTasks: [discard]);

      await cubit.enter(AppRole.rescuer);
      expect((cubit.state as SessionActive).user.id, 'rescuer-1');
      expect(repository.savedRole, AppRole.rescuer);

      await cubit.exit();
      expect(cubit.state, isA<SessionSignedOut>());
      expect(repository.savedRole, isNull);
      expect(discard.runs, 1);
    },
  );
}
