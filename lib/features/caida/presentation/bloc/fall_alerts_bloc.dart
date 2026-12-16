import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/restartable.dart';
import '../../domain/entities/fall_report.dart';
import '../../domain/usecases/acknowledge_fall_alert.dart';
import '../../domain/usecases/watch_fall_alerts.dart';

class FallAlertsState {
  const FallAlertsState({
    this.alerts = const [],
    this.connectionProblem = false,
  });

  /// Alertas no vistas, la más reciente primero.
  final List<FallReport> alerts;

  /// No se pudo consultar o escuchar las alertas: el rescatista debe saberlo.
  final bool connectionProblem;
}

sealed class FallAlertsEvent {
  const FallAlertsEvent();
}

/// Al abrir la pantalla o al pulsar "Reintentar".
final class FallAlertsWatchRequested extends FallAlertsEvent {
  const FallAlertsWatchRequested();
}

final class FallAlertAcknowledged extends FallAlertsEvent {
  const FallAlertAcknowledged(this.alertId);
  final String alertId;
}

/// Avisos de posible caída en la pantalla del rescatista.
class FallAlertsBloc extends Bloc<FallAlertsEvent, FallAlertsState> {
  FallAlertsBloc({required this._watchAlerts, required this._acknowledge})
    : super(const FallAlertsState()) {
    on<FallAlertsWatchRequested>(_onWatch, transformer: restartable());
    on<FallAlertAcknowledged>(_onAcknowledged);
  }

  final WatchFallAlerts _watchAlerts;
  final AcknowledgeFallAlert _acknowledge;

  Future<void> _onWatch(
    FallAlertsWatchRequested event,
    Emitter<FallAlertsState> emit,
  ) async {
    emit(FallAlertsState(alerts: state.alerts));
    await emit.forEach<List<FallReport>>(
      _watchAlerts(),
      onData: (alerts) => FallAlertsState(alerts: alerts),
      onError: (_, _) =>
          FallAlertsState(alerts: state.alerts, connectionProblem: true),
    );
  }

  Future<void> _onAcknowledged(
    FallAlertAcknowledged event,
    Emitter<FallAlertsState> emit,
  ) async {
    try {
      await _acknowledge(event.alertId);
    } catch (_) {
      // Si no se pudo guardar, la alerta sigue visible.
    }
  }
}
