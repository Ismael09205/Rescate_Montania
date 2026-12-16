import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/fall_constants.dart';
import '../bloc/fall_bloc.dart';

/// Cubre la pantalla del andinista durante la cuenta regresiva y la alerta.
class FallCountdownOverlay extends StatelessWidget {
  const FallCountdownOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallBloc, FallState>(
      buildWhen: (previous, current) =>
          previous.phase != current.phase ||
          previous.remaining != current.remaining,
      builder: (context, state) => AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.normal),
        switchInCurve: AppMotion.curve,
        switchOutCurve: AppMotion.curve,
        transitionBuilder: AppMotion.fadeScale,
        child: switch (state.phase) {
          FallPhase.monitoring => const SizedBox.shrink(),
          FallPhase.countdown => _Countdown(remaining: state.remaining),
          FallPhase.sendingAlert => const _AlertPanel(
            icon: Icons.cell_tower,
            title: 'Enviando alerta al rescatista…',
            message:
                'Si no hay conexión, se sigue intentando. Se marca como '
                'enviada solo cuando el servidor la confirma.',
            showProgress: true,
          ),
          FallPhase.alertSent => _AlertPanel(
            icon: Icons.check_circle_outline,
            title: 'Alerta enviada al rescatista',
            message: 'El rescatista recibió el aviso de posible caída.',
            actionLabel: 'Volver al monitoreo',
            onAction: () => context.read<FallBloc>().add(
              const FallBackToMonitoringPressed(),
            ),
          ),
        },
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    // El número y los segmentos salen del tiempo restante del BLoC.
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    final totalSegments = fallCountdownDuration.inSeconds;
    return Material(
      color: AppColors.warningSurface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.2),
            radius: 0.8,
            colors: [
              AppColors.warning.withValues(alpha: 0.22),
              AppColors.warningSurface.withValues(alpha: 0),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpace.xl),
                const Text(
                  'Posible caída',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title,
                ),
                Expanded(
                  child: Center(
                    child: SizedBox.square(
                      dimension: AppSize.countdownRing,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _SegmentRingPainter(
                            lit: seconds.clamp(0, totalSegments),
                            total: totalSegments,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FittedBox(
                                  child: Text(
                                    '$seconds',
                                    style: AppTextStyles.countdown.copyWith(
                                      color: AppColors.warning,
                                    ),
                                  ),
                                ),
                                const Text(
                                  'segundos',
                                  style: AppTextStyles.label,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Si no respondes, se avisará al rescatista.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpace.l),
                // El único botón de la pantalla: grande, usable con guantes.
                PrimaryButton(
                  label: 'Estoy bien',
                  height: AppSize.imOkHeight,
                  textStyle: AppTextStyles.title.copyWith(
                    color: AppColors.onAccent,
                  ),
                  onPressed: () =>
                      context.read<FallBloc>().add(const FallImOkPressed()),
                ),
                const SizedBox(height: AppSpace.m),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Anillo de segmentos: se apaga uno por segundo.
class _SegmentRingPainter extends CustomPainter {
  const _SegmentRingPainter({required this.lit, required this.total});

  final int lit;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 14;
    const gap = 0.07;
    final sweep = 2 * math.pi / total;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < total; i++) {
      final on = i < lit;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.butt
        ..color = on
            ? AppColors.warning
            : AppColors.warning.withValues(alpha: 0.12);
      if (on) {
        canvas.drawArc(
          rect,
          -math.pi / 2 + i * sweep + gap / 2,
          sweep - gap,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 28
            ..color = AppColors.warning.withValues(alpha: 0.18)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
      canvas.drawArc(
        rect,
        -math.pi / 2 + i * sweep + gap / 2,
        sweep - gap,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SegmentRingPainter old) =>
      old.lit != lit || old.total != total;
}

class _AlertPanel extends StatelessWidget {
  const _AlertPanel({
    required this.icon,
    required this.title,
    required this.message,
    this.showProgress = false,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showProgress;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.dangerSurface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (showProgress)
                      const SizedBox.square(
                        dimension: AppSize.roleIcon,
                        child: CircularProgressIndicator(
                          color: AppColors.danger,
                        ),
                      )
                    else
                      Icon(
                        icon,
                        color: AppColors.danger,
                        size: AppSize.panelIcon,
                      ),
                    const SizedBox(height: AppSpace.l),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: AppSpace.s),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (actionLabel != null)
                PrimaryButton(label: actionLabel!, onPressed: onAction),
              const SizedBox(height: AppSpace.m),
            ],
          ),
        ),
      ),
    );
  }
}
