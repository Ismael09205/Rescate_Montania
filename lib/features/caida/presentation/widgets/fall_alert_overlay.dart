import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/periodic_builder.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/fall_report.dart';
import '../../domain/fall_constants.dart';
import '../bloc/fall_alerts_bloc.dart';

/// Aviso de posible caída sobre la pantalla del rescatista: borde rojo
/// brillante y tarjeta de alerta. Se ve en cualquier vista, también en el chat.
class FallAlertOverlay extends StatelessWidget {
  const FallAlertOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallAlertsBloc, FallAlertsState>(
      buildWhen: (p, c) => p.alerts != c.alerts,
      builder: (context, state) => AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.slow),
        switchInCurve: AppMotion.curve,
        switchOutCurve: AppMotion.curve,
        transitionBuilder: AppMotion.fadeSlideUp,
        child: state.alerts.isEmpty
            ? const SizedBox.shrink()
            : _AlertLayer(key: ValueKey(state.alerts.first.id), state: state),
      ),
    );
  }
}

class _AlertLayer extends StatelessWidget {
  const _AlertLayer({super.key, required this.state});

  final FallAlertsState state;

  @override
  Widget build(BuildContext context) {
    final alert = state.alerts.first;
    return Stack(
      children: [
        const Positioned.fill(child: IgnorePointer(child: _GlowBorder())),
        Positioned(
          left: AppSpace.screen,
          right: AppSpace.screen,
          bottom: AppSpace.screen,
          child: SafeArea(
            top: false,
            child: _AlertCard(
              alert: alert,
              others: state.alerts.length - 1,
              onAcknowledge: () => context.read<FallAlertsBloc>().add(
                FallAlertAcknowledged(alert.id),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlowBorder extends StatelessWidget {
  const _GlowBorder();

  @override
  Widget build(BuildContext context) =>
      const RepaintBoundary(child: CustomPaint(painter: _GlowPainter()));
}

/// Brillo rojo solo en el borde de la pantalla.
class _GlowPainter extends CustomPainter {
  const _GlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 28
          ..color = AppColors.danger.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      )
      ..drawRect(
        rect.deflate(1.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppColors.danger,
      );
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) => false;
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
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
    final position = alert.position;
    final secondary = AppTextStyles.body.copyWith(
      color: AppColors.textSecondary,
    );
    return AppCard(
      color: AppColors.dangerSurface,
      borderColor: AppColors.danger,
      child: PeriodicBuilder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: AppSize.roleIcon,
            ),
            const SizedBox(height: AppSpace.s),
            const Text(
              'Posible caída del andinista',
              textAlign: TextAlign.center,
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              'No respondió en ${fallCountdownDuration.inSeconds} segundos.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.danger),
            ),
            const SizedBox(height: AppSpace.m),
            Text(
              'Detectada a las '
              '${TimeFormat.ecuadorTimeWithSeconds(alert.detectedAt)}, '
              '${TimeFormat.age(alert.detectedAt, clock.nowUtc())}.',
              style: secondary,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              position == null
                  ? 'Sin posición conocida.'
                  : 'Última posición conocida: '
                        '${position.latitude.toStringAsFixed(5)}, '
                        '${position.longitude.toStringAsFixed(5)}, '
                        'obtenida a las '
                        '${TimeFormat.ecuadorTimeWithSeconds(position.recordedAt)}.',
              style: secondary,
            ),
            if (others > 0) ...[
              const SizedBox(height: AppSpace.xs),
              Text(
                others == 1
                    ? 'Hay 1 aviso más sin revisar.'
                    : 'Hay $others avisos más sin revisar.',
                style: AppTextStyles.label,
              ),
            ],
            const SizedBox(height: AppSpace.m),
            PrimaryButton(label: 'Entendido', onPressed: onAcknowledge),
          ],
        ),
      ),
    );
  }
}

/// Aviso de que las alertas podrían no estar llegando.
class FallConnectionWarning extends StatelessWidget {
  const FallConnectionWarning({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallAlertsBloc, FallAlertsState>(
      buildWhen: (p, c) => p.connectionProblem != c.connectionProblem,
      builder: (context, state) {
        if (!state.connectionProblem) return const SizedBox.shrink();
        return ColoredBox(
          color: AppColors.dangerSurface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              AppSpace.xs,
              AppSpace.xs,
              AppSpace.xs,
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_off, color: AppColors.danger),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Text(
                    'Sin conexión: los avisos de posible caída podrían no '
                    'estar llegando.',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<FallAlertsBloc>().add(
                    const FallAlertsWatchRequested(),
                  ),
                  child: const Text('Reintentar', maxLines: 1, softWrap: false),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
