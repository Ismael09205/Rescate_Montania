import '../entities/chat_message.dart';

abstract interface class ChatRepository {
  /// Mensajes del chat en orden, en tiempo real, incluidos los no enviados.
  Stream<List<ChatMessage>> watchMessages(String climberId);

  /// Guarda el mensaje en el teléfono y trata de enviarlo.
  Future<void> send(ChatMessage message);

  /// Reintenta enviar los mensajes pendientes o fallidos.
  Future<void> retryPending();
}
