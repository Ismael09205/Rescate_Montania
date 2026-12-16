import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import 'one_line_text.dart';

/// Botón principal: fondo `accent`, texto `onAccent`, en una sola línea.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = AppSize.buttonHeight,
    this.textStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final text = OneLineText(
      label,
      style: textStyle,
      alignment: Alignment.center,
    );
    return SizedBox(
      height: height,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        child: icon == null
            ? text
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: AppSize.icon),
                  const SizedBox(width: AppSpace.s),
                  Flexible(child: text),
                ],
              ),
      ),
    );
  }
}
