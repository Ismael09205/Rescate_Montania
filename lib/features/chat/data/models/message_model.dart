import '../../domain/entities/chat_message.dart';

abstract final class MessageModel {
  /// Fila para la tabla `messages` de Supabase.
  static Map<String, Object?> toRemoteRow(ChatMessage m) => {
    'id': m.id,
    'climber_id': m.climberId,
    'sender_role': m.senderRole.name,
    'body': m.body,
    'sent_at': m.sentAt.toUtc().toIso8601String(),
  };

  static ChatMessage fromRemoteRow(Map<String, dynamic> row) => ChatMessage(
    id: row['id'] as String,
    climberId: row['climber_id'] as String,
    senderRole: SenderRole.values.byName(row['sender_role'] as String),
    body: row['body'] as String,
    sentAt: DateTime.parse(row['sent_at'] as String).toUtc(),
    status: DeliveryStatus.sent,
  );

  /// Fila para la cola local.
  static Map<String, Object?> toLocalRow(ChatMessage m) => {
    ...toRemoteRow(m),
    'status': m.status.name,
  };

  static ChatMessage fromLocalRow(Map<String, Object?> row) => ChatMessage(
    id: row['id']! as String,
    climberId: row['climber_id']! as String,
    senderRole: SenderRole.values.byName(row['sender_role']! as String),
    body: row['body']! as String,
    sentAt: DateTime.parse(row['sent_at']! as String).toUtc(),
    status: DeliveryStatus.values.byName(row['status']! as String),
  );
}
