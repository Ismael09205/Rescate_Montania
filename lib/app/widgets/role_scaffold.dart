import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/session/domain/app_user.dart';
import '../../core/session/presentation/session_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/one_line_text.dart';

/// Estructura común de las pantallas de rol: "Salir" arriba a la izquierda,
/// título y acceso al chat a la derecha.
///
/// El botón atrás de Android cierra el chat si está abierto; si no, hace lo
/// mismo que "Salir" (HU001, escenario 2).
class RoleScaffold extends StatelessWidget {
  const RoleScaffold({
    super.key,
    required this.user,
    required this.body,
    this.canExit = true,
    this.chatOpen = false,
    this.onToggleChat,
  });

  final AppUser user;
  final Widget body;

  /// false durante la cuenta regresiva: salir no puede cancelar una alerta.
  final bool canExit;
  final bool chatOpen;
  final VoidCallback? onToggleChat;

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (chatOpen) {
          onToggleChat?.call();
        } else if (canExit) {
          session.exit();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: AppSize.leadingWidth,
          leading: TextButton(
            onPressed: canExit ? session.exit : null,
            child: const OneLineText('Salir', alignment: Alignment.center),
          ),
          title: OneLineText(
            chatOpen ? 'Chat' : user.displayName,
            alignment: Alignment.center,
          ),
          actions: [
            if (onToggleChat != null)
              IconButton(
                tooltip: chatOpen ? 'Cerrar chat' : 'Abrir chat',
                onPressed: onToggleChat,
                icon: Icon(
                  chatOpen ? Icons.close : Icons.chat_bubble_outline,
                  color: AppColors.accent,
                ),
              ),
            const SizedBox(width: AppSpace.s),
          ],
        ),
        body: body,
      ),
    );
  }
}
