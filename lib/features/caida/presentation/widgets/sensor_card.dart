import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/accelerometer_reading.dart';
import '../../domain/fall_constants.dart';
import '../bloc/fall_bloc.dart';

/// Lectura del acelerómetro y controles del simulador. Es la misma tarjeta
/// para ambas fuentes: en modo real los controles se ven deshabilitados.
class SensorCard extends StatelessWidget {
  const SensorCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<FallBloc, FallState>(
          builder: (context, state) {
            final bloc = context.read<FallBloc>();
            final reading = state.reading;
            final monitoring = state.phase == FallPhase.monitoring;
            final simulatorControls = monitoring && state.simulatorOn;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Detección de caídas', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (state.sensorFailed) ...[
                  Text(
                    'No se pudo leer el acelerómetro. No se están detectando '
                    'caídas.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => bloc.add(const FallMonitoringStarted()),
                    child: const Text('Reintentar'),
                  ),
                ] else if (reading == null)
                  const Text('Esperando lectura del sensor…')
                else
                  _ReadingView(reading: reading),
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Modo simulado'),
                  value: state.simulatorOn,
                  onChanged: monitoring
                      ? (on) => bloc.add(FallSimulatorToggled(on))
                      : null,
                ),
                Text(
                  'Lectura simulada: '
                  '${state.simulatedMagnitude.toStringAsFixed(1)} m/s²',
                ),
                Slider(
                  min: simulatorMinMagnitude,
                  max: simulatorMaxMagnitude,
                  value: state.simulatedMagnitude,
                  onChanged: simulatorControls
                      ? (v) => bloc.add(FallSimulatedMagnitudeChanged(v))
                      : null,
                ),
                FilledButton(
                  onPressed: simulatorControls
                      ? () => bloc.add(const FallSimulationRequested())
                      : null,
                  child: const Text('Simular caída'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReadingView extends StatelessWidget {
  const _ReadingView({required this.reading});

  final AccelerometerReading reading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // El texto sale del origen de la lectura, no de una variable de la pantalla.
    final isReal = reading.source == ReadingSource.real;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isReal ? Colors.green.shade100 : Colors.orange.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            isReal ? 'Real' : 'Simulada: no se detectan caídas reales',
            style: theme.textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${reading.magnitude.toStringAsFixed(1)} m/s²',
          style: theme.textTheme.headlineMedium,
        ),
        Text(
          'x: ${reading.x.toStringAsFixed(1)}   '
          'y: ${reading.y.toStringAsFixed(1)}   '
          'z: ${reading.z.toStringAsFixed(1)}',
        ),
      ],
    );
  }
}
