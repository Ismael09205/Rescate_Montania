import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Vista principal y una capa que sube desde abajo (por ejemplo, el chat).
/// Las dos siguen vivas; la que no se ve no recibe toques ni anima.
class SlidingLayer extends StatelessWidget {
  const SlidingLayer({
    super.key,
    required this.open,
    required this.base,
    required this.layer,
  });

  final bool open;
  final Widget base;
  final Widget layer;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.slow);
    return Stack(
      children: [
        Positioned.fill(
          child: TickerMode(
            enabled: !open,
            child: IgnorePointer(ignoring: open, child: base),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !open,
            child: AnimatedSlide(
              offset: open ? Offset.zero : const Offset(0, 0.08),
              duration: duration,
              curve: AppMotion.curve,
              child: AnimatedOpacity(
                opacity: open ? 1 : 0,
                duration: duration,
                curve: AppMotion.curve,
                child: TickerMode(
                  enabled: open,
                  child: ColoredBox(color: AppColors.background, child: layer),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
