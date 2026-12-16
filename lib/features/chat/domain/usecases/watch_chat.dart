import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class WatchChat {
  const WatchChat(this._repository, {required this.climberId});

  final ChatRepository _repository;
  final String climberId;

  Stream<List<ChatMessage>> call() => _repository.watchMessages(climberId);
}
