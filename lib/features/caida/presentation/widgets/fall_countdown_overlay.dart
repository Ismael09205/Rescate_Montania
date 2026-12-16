import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/fall_bloc.dart';

/// Cubre la pantalla del andinista durante la cuenta regresiva y la alerta.
class FallCountdownOverlay extends StatelessWidget {
  const FallCountdownOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallBloc, FallState>(
      builder: (context, state) => switch (state.phase) {
        FallPhase.monitoring => const SizedBox.shrink(),
        FallPhase.countdown => _Countdown(state: state),
        FallPhase.sendingAlert => const _Panel(
          color: Color(0xFFB71C1C),
          title: 'Enviando alerta al rescatista…',
          message:
              'Si no hay conexión, se sigue intentando. La alerta se marca '
              'como enviada solo cuando el servidor la confirma.',
          showProgress: true,
        ),
        FallPhase.alertSent => _Panel(
          color: const Color(0xFFB71C1C),
          title: 'Alerta enviada al rescatista',
          message: 'El rescatista recibió el aviso de posible caída.',
          actionLabel: 'Volver al monitoreo',
          onAction: () =>
              context.read<FallBloc>().add(const FallBackToMonitoringPressed()),
        ),
      },
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.state});

  final FallState state;

  @override
  Widget build(BuildContext context) {
    final seconds = (state.remaining.inMilliseconds / 1000).ceil();
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: const Color(0xFFB71C1C),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Posible caída',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Si no respondes, se avisará al rescatista en',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              Text(
                '$seconds',
                textAlign: TextAlign.center,
                style: textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 96,
                ),
              ),
              const SizedBox(height: 16),
              // Botón grande, usable con guantes.
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFB71C1C),
                    textStyle: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () =>
                      context.read<FallBloc>().add(const FallImOkPressed()),
                  child: const Text('Estoy bien'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.color,
    required this.title,
    required this.message,
    this.showProgress = false,
    this.actionLabel,
    this.onAction,
  });

  final Color color;
  final String title;
  final String message;
  final bool showProgress;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: color,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showProgress)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: 32),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: color,
                  ),
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
