import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/restartable.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/send_chat_message.dart';
import '../../domain/usecases/watch_chat.dart';

sealed class ChatState {
  const ChatState();
}

final class ChatLoading extends ChatState {
  const ChatLoading();
}

/// Mensajes en orden. Si la lista está vacía, la pantalla muestra el estado vacío.
final class ChatLoaded extends ChatState {
  const ChatLoaded(this.messages);
  final List<ChatMessage> messages;
}

final class ChatFailure extends ChatState {
  const ChatFailure();
}

sealed class ChatEvent {
  const ChatEvent();
}

/// Al abrir el chat o al pulsar "Reintentar".
final class ChatOpened extends ChatEvent {
  const ChatOpened();
}

final class ChatMessageSubmitted extends ChatEvent {
  const ChatMessageSubmitted(this.body);
  final String body;
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required this._watchChat,
    required this._sendMessage,
    required this.myRole,
  }) : super(const ChatLoading()) {
    on<ChatOpened>(_onOpened, transformer: restartable());
    on<ChatMessageSubmitted>(_onSubmitted);
  }

  final WatchChat _watchChat;
  final SendChatMessage _sendMessage;

  /// Rol de quien usa este teléfono.
  final SenderRole myRole;

  Future<void> _onOpened(ChatOpened event, Emitter<ChatState> emit) async {
    if (state is! ChatLoaded) emit(const ChatLoading());
    await emit.forEach<List<ChatMessage>>(
      _watchChat(),
      onData: ChatLoaded.new,
      onError: (_, _) => state is ChatLoaded ? state : const ChatFailure(),
    );
  }

  Future<void> _onSubmitted(
    ChatMessageSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _sendMessage(body: event.body, sender: myRole);
    } catch (_) {
      // El mensaje queda en la cola local y se muestra como fallido.
    }
  }
}
