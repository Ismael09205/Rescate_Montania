import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/contour_background.dart';
import '../../../../core/widgets/state_message.dart';
import '../../domain/chat_constants.dart';
import '../../domain/entities/chat_message.dart';
import '../bloc/chat_bloc.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return ContourBackground(
      color: AppColors.contour.withValues(alpha: 0.04),
      center: const Alignment(-0.4, 0.3),
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatBloc, ChatState>(
              builder: (context, state) => switch (state) {
                ChatLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                ChatFailure() => Padding(
                  padding: const EdgeInsets.all(AppSpace.l),
                  child: Center(
                    child: StateMessage(
                      icon: Icons.cloud_off,
                      color: AppColors.danger,
                      title: 'No se pudo cargar el chat',
                      message: 'Revisa la conexión del teléfono.',
                      actions: [
                        StateAction(
                          'Reintentar',
                          () =>
                              context.read<ChatBloc>().add(const ChatOpened()),
                        ),
                      ],
                    ),
                  ),
                ),
                ChatLoaded(:final messages) when messages.isEmpty =>
                  const Padding(
                    padding: EdgeInsets.all(AppSpace.l),
                    child: Center(
                      child: StateMessage(
                        icon: Icons.chat_bubble_outline,
                        title: 'Aún no hay mensajes',
                        message: 'Escribe el primero abajo.',
                      ),
                    ),
                  ),
                ChatLoaded(:final messages) => _MessageList(
                  messages: messages,
                  myRole: context.read<ChatBloc>().myRole,
                ),
              },
            ),
          ),
          const _Composer(),
        ],
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.messages, required this.myRole});

  final List<ChatMessage> messages;
  final SenderRole myRole;

  @override
  Widget build(BuildContext context) {
    // Lista invertida: el mensaje más nuevo queda abajo, junto al campo de texto.
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(AppSpace.screen),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        return message.senderRole == SenderRole.system
            ? _SystemMessage(message: message)
            : _Bubble(message: message, isMine: message.senderRole == myRole);
      },
    );
  }
}

IconData _roleIcon(SenderRole role) => switch (role) {
  SenderRole.climber => Icons.hiking,
  SenderRole.rescuer => Icons.health_and_safety_outlined,
  SenderRole.system => Icons.info_outline,
};

class _DeliveryInfo extends StatelessWidget {
  const _DeliveryInfo({required this.status});

  final DeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, text, color) = switch (status) {
      DeliveryStatus.pending => (
        Icons.schedule,
        'Pendiente',
        AppColors.textSecondary,
      ),
      DeliveryStatus.sent => (Icons.done, 'Enviado', AppColors.textSecondary),
      DeliveryStatus.failed => (
        Icons.error_outline,
        'No enviado, se reintentará',
        AppColors.danger,
      ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSpace.m - 2, color: color),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: Text(text, style: AppTextStyles.label.copyWith(color: color)),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.isMine});

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final time = TimeFormat.ecuadorTime(message.sentAt);
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(AppRadius.control),
      topRight: const Radius.circular(AppRadius.control),
      bottomLeft: Radius.circular(isMine ? AppRadius.control : AppSpace.xs),
      bottomRight: Radius.circular(isMine ? AppSpace.xs : AppRadius.control),
    );
    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.72,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.m - 2,
        AppSpace.s + 2,
        AppSpace.m - 2,
        AppSpace.s,
      ),
      decoration: BoxDecoration(
        color: isMine ? AppColors.forest : AppColors.surfaceHigh,
        borderRadius: radius,
        border: isMine
            ? Border.all(color: AppColors.accent.withValues(alpha: 0.25))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message.body, style: AppTextStyles.body),
          const SizedBox(height: AppSpace.xs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(time, style: AppTextStyles.label),
              if (isMine) ...[
                const SizedBox(width: AppSpace.s),
                Flexible(child: _DeliveryInfo(status: message.status)),
              ],
            ],
          ),
        ],
      ),
    );
    final avatar = Container(
      width: AppSize.iconLarge,
      height: AppSize.iconLarge,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: Icon(
        _roleIcon(message.senderRole),
        size: AppSize.iconSmall,
        color: isMine ? AppColors.accent : AppColors.textSecondary,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        mainAxisAlignment: isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: isMine
            ? [
                Flexible(child: bubble),
                const SizedBox(width: AppSpace.s),
                avatar,
              ]
            : [
                avatar,
                const SizedBox(width: AppSpace.s),
                Flexible(child: bubble),
              ],
      ),
    );
  }
}

/// Los mensajes del sistema no son burbujas: tarjeta ancha, centrada, con ícono
/// y franja lateral. Rojo para la alerta, verde para "está bien".
class _SystemMessage extends StatelessWidget {
  const _SystemMessage({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isAlert = message.body.startsWith('Alerta');
    final color = isAlert ? AppColors.danger : AppColors.accent;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isAlert ? AppColors.dangerSurface : AppColors.surface,
            border: Border(left: BorderSide(color: color, width: 4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.m - 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isAlert ? Icons.warning_amber : Icons.verified_outlined,
                  color: color,
                ),
                const SizedBox(width: AppSpace.m - 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(message.body, style: AppTextStyles.body),
                      const SizedBox(height: AppSpace.xs),
                      Row(
                        children: [
                          Text(
                            'Sistema, ${TimeFormat.ecuadorTime(message.sentAt)}',
                            style: AppTextStyles.label,
                          ),
                          if (message.status != DeliveryStatus.sent) ...[
                            const SizedBox(width: AppSpace.s),
                            Flexible(
                              child: _DeliveryInfo(status: message.status),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer();

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _controller = TextEditingController();
  bool _canSend = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSubmitted(text));
    _controller.clear();
    setState(() => _canSend = false);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.surfaceHigh)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLength: maxMessageLength,
                  minLines: 1,
                  maxLines: 4,
                  style: AppTextStyles.body,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Escribe un mensaje',
                    counterText: '',
                  ),
                  onChanged: (value) {
                    final canSend = value.trim().isNotEmpty;
                    if (canSend != _canSend) {
                      setState(() => _canSend = canSend);
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpace.s),
              SizedBox.square(
                dimension: AppSize.buttonHeight,
                child: IconButton.filled(
                  tooltip: 'Enviar',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.onAccent,
                    disabledBackgroundColor: AppColors.surfaceHigh,
                    disabledForegroundColor: AppColors.textSecondary,
                  ),
                  onPressed: _canSend ? _send : null,
                  icon: const Icon(Icons.send),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
