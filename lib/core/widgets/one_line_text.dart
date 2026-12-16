import 'package:flutter/widgets.dart';

/// Texto en una sola línea que se encoge si no cabe. Nunca deja una letra
/// suelta en la línea de abajo (por ejemplo "Guarda" y "r").
class OneLineText extends StatelessWidget {
  const OneLineText(this.text, {super.key, this.style, this.alignment});

  final String text;
  final TextStyle? style;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment ?? AlignmentDirectional.centerStart,
      child: Text(text, style: style, maxLines: 1, softWrap: false),
    );
  }
}
