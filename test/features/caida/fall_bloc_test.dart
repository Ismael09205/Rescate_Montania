import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/features/caida/domain/entities/accelerometer_reading.dart';
import 'package:rescate_montania/features/caida/domain/usecases/control_sensor_source.dart';
import 'package:rescate_montania/features/caida/domain/usecases/monitor_falls.dart';
import 'package:rescate_montania/features/caida/domain/usecases/resolve_fall.dart';
import 'package:rescate_montania/features/caida/presentation/bloc/fall_bloc.dart';

import '../../support/fake_clock.dart';

/// Entrega directamente el evento "posible caída", sin datos del sensor.
class _FakeMonitor implements MonitorFalls {
  final events = StreamController<FallMonitorEvent>();

  @override
  Stream<FallMonitorEvent> call() => events.stream;

  @override
  void reset() {}
}

class _FakeControl implements ControlSensorSource {
  final toggles = <bool>[];

  @override
  void useSimulator(bool simulated) => toggles.add(simulated);

  @override
  void setSimulatedMagnitude(double magnitude) {}

  @override
  void simulateFall() {}
}

class _FakeResolve implements ResolveFall {
  final calls = <String>[];
  final alertConfirmation = Completer<void>();

  @override
  String get climberId => 'climber-1';

  @override
  Future<void> dismissed({
    required DateTime detectedAt,
    required bool isSimulated,
  }) async => calls.add('dismissed');

  @override
  Future<void> alerted({
    required DateTime detectedAt,
    required bool isSimulated,
  }) {
    calls.add('alerted:$isSimulated');
    return alertConfirmation.future;
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeClock clock;
  late _FakeMonitor monitor;
  late _FakeControl control;
  late _FakeResolve resolve;
  late StreamController<void> ticks;
  late FallBloc bloc;

  setUp(() async {
    clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    monitor = _FakeMonitor();
    control = _FakeControl();
    resolve = _FakeResolve();
    ticks = StreamController<void>.broadcast();
    bloc = FallBloc(
      monitorFalls: monitor,
      controlSource: control,
      resolveFall: resolve,
      clock: clock,
      countdownTicker: () => ticks.stream,
    )..add(const FallMonitoringStarted());
    await _settle();
    monitor.events.add(
      PossibleFallDetected(
        AccelerometerReading(
          x: 0,
          y: 0,
          z: 30,
          timestamp: clock.now,
          source: ReadingSource.simulated,
        ),
      ),
    );
    await _settle();
  });

  tearDown(() => bloc.close());

  test('posible caída inicia la cuenta regresiva de 20 segundos', () {
    expect(bloc.state.phase, FallPhase.countdown);
    expect(bloc.state.remaining, const Duration(seconds: 20));
  });

  test('"Estoy bien" vuelve al monitoreo sin avisar al rescatista', () async {
    bloc.add(const FallImOkPressed());
    await _settle();
    expect(bloc.state.phase, FallPhase.monitoring);
    expect(resolve.calls, ['dismissed']);
  });

  test(
    'el tiempo se calcula con la hora de inicio, no con los ticks',
    () async {
      clock.advance(const Duration(seconds: 5));
      ticks.add(null);
      await _settle();
      expect(bloc.state.remaining, const Duration(seconds: 15));
    },
  );

  test(
    'al llegar a cero se envía la alerta y espera la confirmación',
    () async {
      clock.advance(const Duration(seconds: 20));
      ticks.add(null);
      await _settle();
      expect(bloc.state.phase, FallPhase.sendingAlert);
      expect(resolve.calls, ['alerted:true']);

      resolve.alertConfirmation.complete();
      await _settle();
      expect(bloc.state.phase, FallPhase.alertSent);
    },
  );

  test('no se cambia de fuente durante la cuenta regresiva', () async {
    bloc.add(const FallSimulatorToggled(true));
    await _settle();
    expect(control.toggles, isEmpty);
  });
}
