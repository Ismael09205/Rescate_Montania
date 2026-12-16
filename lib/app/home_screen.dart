import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/session/domain/app_role.dart';
import '../core/session/presentation/session_cubit.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_text_styles.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/one_line_text.dart';
import 'widgets/volcano_painter.dart';

/// Pantalla de inicio: se elige el rol (HU001, escenario 1).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  /// Una sola entrada escalonada: volcán, curvas de nivel, título y tarjetas.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: AppMotion.entrance,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else if (_entrance.isDismissed) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Animation<double> _step(double begin, double end) => CurvedAnimation(
    parent: _entrance,
    curve: Interval(begin, end, curve: AppMotion.curve),
  );

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>();
    final lines = _step(0.2, 0.7);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Reveal(
              animation: _step(0, 0.4),
              child: const Padding(
                padding: EdgeInsets.all(AppSpace.screen),
                child: _Header(),
              ),
            ),
            Expanded(
              child: _Reveal(
                animation: _step(0, 0.5),
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: lines,
                    builder: (_, _) => CustomPaint(
                      painter: VolcanoPainter(progress: lines.value),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screen,
                AppSpace.s,
                AppSpace.screen,
                AppSpace.l,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Reveal(
                    animation: _step(0.3, 0.7),
                    child: const OneLineText(
                      'Selecciona tu rol',
                      style: AppTextStyles.title,
                      alignment: Alignment.center,
                    ),
                  ),
                  const SizedBox(height: AppSpace.m),
                  _Reveal(
                    animation: _step(0.45, 0.85),
                    child: _RoleCard(
                      icon: Icons.hiking,
                      label: 'Entrar como andinista',
                      description: 'Comparte tu posición y vigila caídas',
                      onTap: () => session.enter(AppRole.climber),
                    ),
                  ),
                  const SizedBox(height: AppSpace.betweenCards),
                  _Reveal(
                    animation: _step(0.55, 1),
                    child: _RoleCard(
                      icon: Icons.health_and_safety_outlined,
                      label: 'Entrar como rescatista',
                      description: 'Sigue al andinista desde el refugio',
                      onTap: () => session.enter(AppRole.rescuer),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(
          Icons.landscape_outlined,
          color: AppColors.accent,
          size: AppSize.iconLarge,
        ),
        SizedBox(width: AppSpace.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OneLineText(
                'Seguridad en alta montaña',
                style: AppTextStyles.button,
              ),
              OneLineText('Cotopaxi y Chimborazo', style: AppTextStyles.label),
            ],
          ),
        ),
      ],
    );
  }
}

/// Aparece subiendo un poco mientras se hace visible.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

/// Tarjeta grande que funciona como botón. Se hunde un poco al tocarla.
class _RoleCard extends StatefulWidget {
  const _RoleCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (value != _pressed) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: AppMotion.of(context, AppMotion.fast),
      curve: AppMotion.curve,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: _setPressed,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: AppCard(
            borderColor: _pressed ? AppColors.accent : AppColors.surfaceHigh,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.m,
              vertical: AppSpace.m + AppSpace.xs,
            ),
            child: Row(
              children: [
                Icon(
                  widget.icon,
                  color: AppColors.accent,
                  size: AppSize.roleIcon,
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OneLineText(widget.label, style: AppTextStyles.button),
                      const SizedBox(height: AppSpace.xs),
                      Text(widget.description, style: AppTextStyles.label),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
