enum SenderRole { climber, rescuer, system }

/// Pendiente: aún no se intenta o se está enviando. Fallido: el último intento
/// falló y se reintentará al volver la conexión. Enviado: el servidor lo confirmó.
enum DeliveryStatus { pending, sent, failed }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.climberId,
    required this.senderRole,
    required this.body,
    required this.sentAt,
    required this.status,
  });

  final String id;
  final String climberId;
  final SenderRole senderRole;
  final String body;

  /// Hora del teléfono que lo envió, en UTC.
  final DateTime sentAt;
  final DeliveryStatus status;
}
