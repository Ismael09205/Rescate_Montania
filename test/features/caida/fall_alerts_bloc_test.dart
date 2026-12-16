import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/features/caida/domain/entities/fall_report.dart';
import 'package:rescate_montania/features/caida/domain/repositories/fall_event_repository.dart';
import 'package:rescate_montania/features/caida/domain/usecases/acknowledge_fall_alert.dart';
import 'package:rescate_montania/features/caida/domain/usecases/watch_fall_alerts.dart';
import 'package:rescate_montania/features/caida/presentation/bloc/fall_alerts_bloc.dart';

class _FakeFalls implements FallEventRepository {
  final alerts = StreamController<List<FallReport>>();
  final acknowledged = <String>[];

  @override
  Stream<List<FallReport>> watchUnacknowledgedAlerts(String climberId) =>
      alerts.stream;

  @override
  Future<void> acknowledge(String alertId) async => acknowledged.add(alertId);

  @override
  Future<void> send(FallReport report) async {}
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'el rescatista ve el aviso, puede marcarlo y ve si falla la conexión',
    () async {
      final repo = _FakeFalls();
      final bloc = FallAlertsBloc(
        watchAlerts: WatchFallAlerts(repo, climberId: 'climber-1'),
        acknowledge: AcknowledgeFallAlert(repo),
      )..add(const FallAlertsWatchRequested());
      await _settle();

      repo.alerts.add([
        FallReport(
          id: 'f1',
          climberId: 'climber-1',
          outcome: FallOutcome.alerted,
          isSimulated: false,
          detectedAt: DateTime.utc(2026),
          resolvedAt: DateTime.utc(2026),
        ),
      ]);
      await _settle();
      expect(bloc.state.alerts.single.id, 'f1');

      bloc.add(const FallAlertAcknowledged('f1'));
      await _settle();
      expect(repo.acknowledged, ['f1']);

      repo.alerts.addError(Exception());
      await _settle();
      expect(bloc.state.connectionProblem, isTrue);
      expect(bloc.state.alerts, hasLength(1));
      await bloc.close();
    },
  );
}
