import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/metric_text.dart';
import '../../../../core/widgets/one_line_text.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/fall_constants.dart';
import '../bloc/fall_bloc.dart';
import 'seismograph_wave.dart';

/// Lectura del acelerómetro sobre la onda en vivo. Es la misma tarjeta para
/// ambas fuentes: el texto "Real" o "Simulada" sale del origen de la lectura.
class SensorCard extends StatelessWidget {
  const SensorCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallBloc, FallState>(
      buildWhen: (previous, current) =>
          previous.sensorFailed != current.sensorFailed ||
          previous.reading?.source != current.reading?.source ||
          (previous.reading == null) != (current.reading == null),
      builder: (context, state) {
        if (state.sensorFailed) {
          return AppCard(
            color: AppColors.dangerSurface,
            borderColor: AppColors.danger,
            child: StateMessage(
              icon: Icons.sensors_off,
              color: AppColors.danger,
              title: 'No se pudo leer el acelerómetro',
              message: 'No se están detectando caídas.',
              actions: [
                StateAction(
                  'Reintentar',
                  () => context.read<FallBloc>().add(
                    const FallMonitoringStarted(),
                  ),
                ),
              ],
            ),
          );
        }
        final source = state.reading?.source;
        final color = switch (source) {
          ReadingSource.real => StatusColors.real,
          ReadingSource.simulated => StatusColors.simulated,
          null => AppColors.textSecondary,
        };
        return AppCard(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.m,
            AppSpace.m,
            AppSpace.m,
            AppSpace.s,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: _Magnitude()),
                  const SizedBox(width: AppSpace.s),
                  Flexible(
                    child: _SourceBadge(source: source, color: color),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              const Text('Acelerómetro', style: AppTextStyles.label),
              const SizedBox(height: AppSpace.s),
              SeismographWave(color: color),
            ],
          ),
        );
      },
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.source, required this.color});

  final ReadingSource? source;
  final Color color;

  @override
  Widget build(BuildContext context) => switch (source) {
    ReadingSource.real => StatusBadge(
      icon: Icons.sensors,
      label: 'Real',
      color: color,
    ),
    ReadingSource.simulated => StatusBadge(
      icon: Icons.science_outlined,
      label: 'Simulada: no se detectan caídas reales',
      color: color,
    ),
    null => StatusBadge(
      icon: Icons.hourglass_empty,
      label: 'Esperando lectura',
      color: color,
    ),
  };
}

/// Número de la lectura. Solo afecta a lo que se ve: el detector recibe
/// siempre las lecturas sin tocar.
///
/// En reposo, el sensor real tiembla unas décimas con cada lectura. Para que el
/// número no oscile, se muestra un promedio suave mientras las lecturas varían
/// menos de [_movementThreshold]. Si el teléfono se mueve, se muestra la lectura
/// tal cual, sin retraso. Las lecturas simuladas se muestran siempre tal cual.
class _Magnitude extends StatefulWidget {
  const _Magnitude();

  @override
  State<_Magnitude> createState() => _MagnitudeState();
}

class _MagnitudeState extends State<_Magnitude> {
  /// Variación (m/s²) a partir de la cual se considera que el teléfono se mueve.
  static const _movementThreshold = 0.5;

  /// Peso de cada lectura nueva en el promedio de reposo.
  static const _restSmoothing = 0.05;

  /// Cambio mínimo del promedio para actualizar el número en reposo.
  static const _restStep = 0.1;

  double? _average;
  double? _shown;

  void _onReading(AccelerometerReading reading) {
    final value = reading.magnitude;
    final average = _average;
    final moving =
        reading.source == ReadingSource.simulated ||
        average == null ||
        (value - average).abs() >= _movementThreshold;
    if (moving) {
      _average = value;
      if (value != _shown) setState(() => _shown = value);
      return;
    }
    final next = average + (value - average) * _restSmoothing;
    _average = next;
    final shown = _shown;
    if (shown == null || (next - shown).abs() >= _restStep) {
      setState(() => _shown = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    return BlocListener<FallBloc, FallState>(
      listenWhen: (previous, current) =>
          current.reading != null &&
          !identical(previous.reading, current.reading),
      listener: (_, state) => _onReading(state.reading!),
      child: MetricText(
        value: shown == null
            ? '--'
            : shown.toStringAsFixed(1).replaceAll('.', ','),
        unit: 'm/s²',
      ),
    );
  }
}

/// Controles del simulador, siempre en el mismo lugar. En modo real el control
/// deslizante y el botón se ven deshabilitados.
class SimulatorCard extends StatelessWidget {
  const SimulatorCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallBloc, FallState>(
      buildWhen: (previous, current) =>
          previous.phase != current.phase ||
          previous.simulatorOn != current.simulatorOn ||
          previous.simulatedMagnitude != current.simulatedMagnitude,
      builder: (context, state) {
        final bloc = context.read<FallBloc>();
        final monitoring = state.phase == FallPhase.monitoring;
        final controlsEnabled = monitoring && state.simulatorOn;
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: OneLineText(
                      'Modo simulado',
                      style: AppTextStyles.button,
                    ),
                  ),
                  Switch(
                    value: state.simulatorOn,
                    onChanged: monitoring
                        ? (on) => bloc.add(FallSimulatorToggled(on))
                        : null,
                  ),
                ],
              ),
              Row(
                children: [
                  const Expanded(
                    child: OneLineText(
                      'Lectura simulada',
                      style: AppTextStyles.label,
                    ),
                  ),
                  Text(
                    '${state.simulatedMagnitude.toStringAsFixed(1).replaceAll('.', ',')} m/s²',
                    style: AppTextStyles.label.copyWith(
                      color: controlsEnabled
                          ? AppColors.warning
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Slider(
                min: simulatorMinMagnitude,
                max: simulatorMaxMagnitude,
                value: state.simulatedMagnitude,
                onChanged: controlsEnabled
                    ? (v) => bloc.add(FallSimulatedMagnitudeChanged(v))
                    : null,
              ),
              PrimaryButton(
                label: 'Simular caída',
                icon: Icons.south,
                onPressed: controlsEnabled
                    ? () => bloc.add(const FallSimulationRequested())
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
