import '../../../../core/messaging/system_message_sender.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Publica en el chat un mensaje del sistema (por ejemplo, de `caida`).
class SendSystemMessage implements SystemMessageSender {
  const SendSystemMessage(this._repository);

  final ChatRepository _repository;

  @override
  Future<void> sendSystemMessage({
    required String id,
    required String climberId,
    required String body,
    required DateTime sentAt,
  }) => _repository.send(
    ChatMessage(
      id: id,
      climberId: climberId,
      senderRole: SenderRole.system,
      body: body,
      sentAt: sentAt.toUtc(),
      status: DeliveryStatus.pending,
    ),
  );
}
