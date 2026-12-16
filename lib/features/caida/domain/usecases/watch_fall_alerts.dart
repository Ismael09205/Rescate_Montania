import '../entities/fall_report.dart';
import '../repositories/fall_event_repository.dart';

class WatchFallAlerts {
  const WatchFallAlerts(this._repository, {required this.climberId});

  final FallEventRepository _repository;
  final String climberId;

  Stream<List<FallReport>> call() =>
      _repository.watchUnacknowledgedAlerts(climberId);
}
