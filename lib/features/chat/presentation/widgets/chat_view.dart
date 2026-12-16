import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/status_message.dart';
import '../../domain/chat_constants.dart';
import '../../domain/entities/chat_message.dart';
import '../bloc/chat_bloc.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) => switch (state) {
              ChatLoading() => const Center(child: CircularProgressIndicator()),
              ChatFailure() => Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: StatusMessage(
                    icon: Icons.cloud_off,
                    color: Theme.of(context).colorScheme.error,
                    title: 'No se pudo cargar el chat',
                    actionLabel: 'Reintentar',
                    onAction: () =>
                        context.read<ChatBloc>().add(const ChatOpened()),
                  ),
                ),
              ),
              ChatLoaded(:final messages) when messages.isEmpty => const Center(
                child: Text('Aún no hay mensajes'),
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
      padding: const EdgeInsets.all(8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        return message.senderRole == SenderRole.system
            ? _SystemBubble(message: message)
            : _PersonBubble(
                message: message,
                isMine: message.senderRole == myRole,
              );
      },
    );
  }
}

String _statusText(DeliveryStatus status) => switch (status) {
  DeliveryStatus.pending => 'Pendiente',
  DeliveryStatus.sent => 'Enviado',
  DeliveryStatus.failed => 'No enviado, se reintentará',
};

class _PersonBubble extends StatelessWidget {
  const _PersonBubble({required this.message, required this.isMine});

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final author = message.senderRole == SenderRole.climber
        ? 'Andinista'
        : 'Rescatista';
    final time = TimeFormat.ecuadorTime(message.sentAt);
    final failed = message.status == DeliveryStatus.failed;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMine
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(author, style: Theme.of(context).textTheme.labelMedium),
            Text(message.body, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 2),
            Text(
              isMine ? '$time · ${_statusText(message.status)}' : time,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: failed ? colors.error : null),
            ),
          ],
        ),
      ),
    );
  }
}

/// Los mensajes del sistema se distinguen de los escritos por las personas.
class _SystemBubble extends StatelessWidget {
  const _SystemBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = message.status == DeliveryStatus.sent
        ? ''
        : ' · ${_statusText(message.status)}';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        border: Border.all(color: Colors.amber.shade700),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade900),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sistema', style: theme.textTheme.labelMedium),
                Text(message.body, style: theme.textTheme.bodyLarge),
                Text(
                  '${TimeFormat.ecuadorTime(message.sentAt)}$status',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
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
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                maxLength: maxMessageLength,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Escribe un mensaje',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                onChanged: (value) {
                  final canSend = value.trim().isNotEmpty;
                  if (canSend != _canSend) setState(() => _canSend = canSend);
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              iconSize: 32,
              tooltip: 'Enviar',
              onPressed: _canSend ? _send : null,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
