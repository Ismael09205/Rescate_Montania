import '../repositories/chat_repository.dart';

class RetryPendingMessages {
  const RetryPendingMessages(this._repository);

  final ChatRepository _repository;

  Future<void> call() => _repository.retryPending();
}
