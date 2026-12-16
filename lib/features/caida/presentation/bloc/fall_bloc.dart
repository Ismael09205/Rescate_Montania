import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/time/clock.dart';
import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/fall_constants.dart';
import '../../domain/usecases/control_sensor_source.dart';
import '../../domain/usecases/monitor_falls.dart';
import '../../domain/usecases/resolve_fall.dart';

/// monitoreando → cuentaRegresiva → (Estoy bien) monitoreando
///                                → (tiempo agotado) enviandoAlerta → alertaEnviada
enum FallPhase { monitoring, countdown, sendingAlert, alertSent }

class FallState {
  const FallState({
    this.phase = FallPhase.monitoring,
    this.reading,
    this.sensorFailed = false,
    this.simulatorOn = false,
    this.simulatedMagnitude = simulatorRestMagnitude,
    this.countdownStartedAt,
    this.remaining = fallCountdownDuration,
  });

  final FallPhase phase;

  /// Última lectura; su origen dice si es real o simulada.
  final AccelerometerReading? reading;
  final bool sensorFailed;

  /// Posición del interruptor del simulador.
  final bool simulatorOn;
  final double simulatedMagnitude;

  /// Hora en que empezó la cuenta regresiva: el tiempo restante se calcula con ella.
  final DateTime? countdownStartedAt;
  final Duration remaining;

  FallState copyWith({
    FallPhase? phase,
    AccelerometerReading? reading,
    bool? sensorFailed,
    bool? simulatorOn,
    double? simulatedMagnitude,
    DateTime? countdownStartedAt,
    Duration? remaining,
  }) => FallState(
    phase: phase ?? this.phase,
    reading: reading ?? this.reading,
    sensorFailed: sensorFailed ?? this.sensorFailed,
    simulatorOn: simulatorOn ?? this.simulatorOn,
    simulatedMagnitude: simulatedMagnitude ?? this.simulatedMagnitude,
    countdownStartedAt: countdownStartedAt ?? this.countdownStartedAt,
    remaining: remaining ?? this.remaining,
  );
}

sealed class FallEvent {
  const FallEvent();
}

/// Al abrir la pantalla o al pulsar "Reintentar" si el sensor falló.
final class FallMonitoringStarted extends FallEvent {
  const FallMonitoringStarted();
}

final class FallSimulatorToggled extends FallEvent {
  const FallSimulatorToggled(this.on);
  final bool on;
}

final class FallSimulatedMagnitudeChanged extends FallEvent {
  const FallSimulatedMagnitudeChanged(this.magnitude);
  final double magnitude;
}

final class FallSimulationRequested extends FallEvent {
  const FallSimulationRequested();
}

final class FallImOkPressed extends FallEvent {
  const FallImOkPressed();
}

/// Después de "alerta enviada", vuelve a vigilar caídas.
final class FallBackToMonitoringPressed extends FallEvent {
  const FallBackToMonitoringPressed();
}

final class _MonitorEvent extends FallEvent {
  const _MonitorEvent(this.event);
  final FallMonitorEvent event;
}

final class _SensorFailed extends FallEvent {
  const _SensorFailed();
}

final class _CountdownTicked extends FallEvent {
  const _CountdownTicked();
}

final class _AlertConfirmed extends FallEvent {
  const _AlertConfirmed();
}

class FallBloc extends Bloc<FallEvent, FallState> {
  FallBloc({
    required this._monitorFalls,
    required this._controlSource,
    required this._resolveFall,
    required this._clock,
    Stream<void> Function()? countdownTicker,
  }) : _countdownTicker =
           countdownTicker ??
           (() => Stream<void>.periodic(const Duration(milliseconds: 200))),
       super(const FallState()) {
    on<FallMonitoringStarted>(_onStarted);
    on<FallSimulatorToggled>(_onToggled);
    on<FallSimulatedMagnitudeChanged>(_onMagnitude);
    on<FallSimulationRequested>(_onSimulate);
    on<FallImOkPressed>(_onImOk);
    on<FallBackToMonitoringPressed>(_onBackToMonitoring);
    on<_MonitorEvent>(_onMonitorEvent);
    on<_SensorFailed>((_, emit) => emit(state.copyWith(sensorFailed: true)));
    on<_CountdownTicked>(_onTick);
    on<_AlertConfirmed>(_onAlertConfirmed);
  }

  final MonitorFalls _monitorFalls;
  final ControlSensorSource _controlSource;
  final ResolveFall _resolveFall;
  final Clock _clock;
  final Stream<void> Function() _countdownTicker;

  StreamSubscription<FallMonitorEvent>? _readings;
  StreamSubscription<void>? _ticks;
  bool _detectedIsSimulated = false;

  void _onStarted(FallMonitoringStarted event, Emitter<FallState> emit) {
    _readings?.cancel();
    emit(state.copyWith(sensorFailed: false));
    _readings = _monitorFalls().listen(
      (e) => add(_MonitorEvent(e)),
      onError: (_) => add(const _SensorFailed()),
    );
  }

  void _onToggled(FallSimulatorToggled event, Emitter<FallState> emit) {
    // No se cambia de fuente durante una cuenta regresiva o una alerta.
    if (state.phase != FallPhase.monitoring) return;
    _controlSource.useSimulator(event.on);
    emit(state.copyWith(simulatorOn: event.on, sensorFailed: false));
  }

  void _onMagnitude(
    FallSimulatedMagnitudeChanged event,
    Emitter<FallState> emit,
  ) {
    _controlSource.setSimulatedMagnitude(event.magnitude);
    emit(state.copyWith(simulatedMagnitude: event.magnitude));
  }

  void _onSimulate(FallSimulationRequested event, Emitter<FallState> emit) {
    if (state.phase == FallPhase.monitoring && state.simulatorOn) {
      _controlSource.simulateFall();
    }
  }

  void _onMonitorEvent(_MonitorEvent event, Emitter<FallState> emit) {
    final monitorEvent = event.event;
    if (monitorEvent is PossibleFallDetected &&
        state.phase == FallPhase.monitoring) {
      _detectedIsSimulated =
          monitorEvent.reading.source == ReadingSource.simulated;
      emit(
        state.copyWith(
          reading: monitorEvent.reading,
          sensorFailed: false,
          phase: FallPhase.countdown,
          countdownStartedAt: _clock.nowUtc(),
          remaining: fallCountdownDuration,
        ),
      );
      _ticks?.cancel();
      _ticks = _countdownTicker().listen((_) => add(const _CountdownTicked()));
      return;
    }
    emit(state.copyWith(reading: monitorEvent.reading, sensorFailed: false));
  }

  void _onTick(_CountdownTicked event, Emitter<FallState> emit) {
    final startedAt = state.countdownStartedAt;
    if (state.phase != FallPhase.countdown || startedAt == null) return;
    final remaining =
        fallCountdownDuration - _clock.nowUtc().difference(startedAt);
    if (remaining > Duration.zero) {
      emit(state.copyWith(remaining: remaining));
      return;
    }
    // Sin respuesta: el silencio nunca cuenta como "estoy bien".
    _ticks?.cancel();
    emit(
      state.copyWith(phase: FallPhase.sendingAlert, remaining: Duration.zero),
    );
    _resolveFall
        .alerted(detectedAt: startedAt, isSimulated: _detectedIsSimulated)
        .then((_) {
          if (!isClosed) add(const _AlertConfirmed());
        });
  }

  void _onImOk(FallImOkPressed event, Emitter<FallState> emit) {
    final startedAt = state.countdownStartedAt;
    if (state.phase != FallPhase.countdown || startedAt == null) return;
    _ticks?.cancel();
    unawaited(
      _resolveFall
          .dismissed(detectedAt: startedAt, isSimulated: _detectedIsSimulated)
          .catchError((_) {}),
    );
    _monitorFalls.reset();
    emit(
      state.copyWith(
        phase: FallPhase.monitoring,
        remaining: fallCountdownDuration,
      ),
    );
  }

  void _onAlertConfirmed(_AlertConfirmed event, Emitter<FallState> emit) {
    if (state.phase == FallPhase.sendingAlert) {
      emit(state.copyWith(phase: FallPhase.alertSent));
    }
  }

  void _onBackToMonitoring(
    FallBackToMonitoringPressed event,
    Emitter<FallState> emit,
  ) {
    if (state.phase != FallPhase.alertSent) return;
    _monitorFalls.reset();
    emit(
      state.copyWith(
        phase: FallPhase.monitoring,
        remaining: fallCountdownDuration,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _readings?.cancel();
    await _ticks?.cancel();
    return super.close();
  }
}
