/// Publica un mensaje del sistema en el chat. Lo implementa `chat` y lo usa `caida`.
abstract interface class SystemMessageSender {
  /// Guarda el mensaje en el teléfono y lo envía; se reintenta si no hay conexión.
  Future<void> sendSystemMessage({
    required String id,
    required String climberId,
    required String body,
    required DateTime sentAt,
  });
}
