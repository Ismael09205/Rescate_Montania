import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/time/clock.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/periodic_builder.dart';
import '../../domain/entities/fall_report.dart';
import '../bloc/fall_alerts_bloc.dart';

/// Aviso de posible caída en la pantalla del rescatista, visible en cualquier pestaña.
class FallAlertBanner extends StatelessWidget {
  const FallAlertBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallAlertsBloc, FallAlertsState>(
      builder: (context, state) {
        final bloc = context.read<FallAlertsBloc>();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.alerts.isNotEmpty)
              _AlertView(
                alert: state.alerts.first,
                others: state.alerts.length - 1,
                onAcknowledge: () =>
                    bloc.add(FallAlertAcknowledged(state.alerts.first.id)),
              ),
            if (state.connectionProblem)
              MaterialBanner(
                backgroundColor: Colors.orange.shade100,
                leading: const Icon(Icons.cloud_off),
                content: const Text(
                  'Sin conexión con el servidor: los avisos de posible caída '
                  'podrían no estar llegando.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => bloc.add(const FallAlertsWatchRequested()),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _AlertView extends StatelessWidget {
  const _AlertView({
    required this.alert,
    required this.others,
    required this.onAcknowledge,
  });

  final FallReport alert;
  final int others;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final clock = context.read<Clock>();
    final textTheme = Theme.of(context).textTheme;
    const white = TextStyle(color: Colors.white);
    final position = alert.position;
    return Material(
      color: const Color(0xFFB71C1C),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: PeriodicBuilder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Posible caída del andinista',
                      style: textTheme.titleLarge?.merge(white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Detectada a las '
                '${TimeFormat.ecuadorTimeWithSeconds(alert.detectedAt)} '
                '(${TimeFormat.age(alert.detectedAt, clock.nowUtc())}). '
                'No respondió a la cuenta regresiva.',
                style: textTheme.bodyLarge?.merge(white),
              ),
              Text(
                position == null
                    ? 'Sin posición conocida.'
                    : 'Última posición conocida: '
                          '${position.latitude.toStringAsFixed(5)}, '
                          '${position.longitude.toStringAsFixed(5)}, obtenida '
                          'a las ${TimeFormat.ecuadorTimeWithSeconds(position.recordedAt)} '
                          '(${TimeFormat.age(position.recordedAt, clock.nowUtc())}).',
                style: textTheme.bodyLarge?.merge(white),
              ),
              if (others > 0)
                Text(
                  others == 1
                      ? 'Hay 1 aviso más sin revisar.'
                      : 'Hay $others avisos más sin revisar.',
                  style: textTheme.bodyMedium?.merge(white),
                ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFB71C1C),
                ),
                onPressed: onAcknowledge,
                child: const Text('Entendido'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
