import '../repositories/position_repository.dart';

class RetryPendingPositions {
  const RetryPendingPositions(this._repository);

  final PositionRepository _repository;

  Future<void> call() => _repository.retryPending();
}
