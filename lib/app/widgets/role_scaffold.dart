import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/session/domain/app_user.dart';
import '../../core/session/presentation/session_cubit.dart';

/// Estructura común de las pantallas de rol: título, botón "Salir" y
/// el botón atrás de Android, que hace lo mismo que "Salir" (HU001, escenario 2).
class RoleScaffold extends StatelessWidget {
  const RoleScaffold({
    super.key,
    required this.user,
    required this.body,
    this.bottom,
    this.canExit = true,
  });

  final AppUser user;
  final Widget body;
  final PreferredSizeWidget? bottom;

  /// false durante la cuenta regresiva: salir no puede cancelar una alerta.
  final bool canExit;

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && canExit) session.exit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(user.displayName),
          bottom: bottom,
          actions: [
            TextButton(
              onPressed: canExit ? session.exit : null,
              child: const Text('Salir'),
            ),
          ],
        ),
        body: body,
      ),
    );
  }
}
