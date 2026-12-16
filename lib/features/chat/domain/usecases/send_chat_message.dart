import '../../../../core/ids/id_generator.dart';
import '../../../../core/time/clock.dart';
import '../chat_constants.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Envía un mensaje escrito por una persona. Devuelve false si el texto no es válido.
class SendChatMessage {
  const SendChatMessage(
    this._repository,
    this._ids,
    this._clock, {
    required this.climberId,
  });

  final ChatRepository _repository;
  final IdGenerator _ids;
  final Clock _clock;
  final String climberId;

  Future<bool> call({required String body, required SenderRole sender}) async {
    final text = body.trim();
    if (text.isEmpty || text.length > maxMessageLength) return false;
    await _repository.send(
      ChatMessage(
        id: _ids.newId(),
        climberId: climberId,
        senderRole: sender,
        body: text,
        sentAt: _clock.nowUtc(),
        status: DeliveryStatus.pending,
      ),
    );
    return true;
  }
}
