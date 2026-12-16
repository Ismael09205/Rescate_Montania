import '../repositories/fall_event_repository.dart';

class AcknowledgeFallAlert {
  const AcknowledgeFallAlert(this._repository);

  final FallEventRepository _repository;

  Future<void> call(String alertId) => _repository.acknowledge(alertId);
}
