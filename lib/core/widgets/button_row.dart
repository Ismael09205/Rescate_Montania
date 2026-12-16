import 'package:flutter/widgets.dart';

import '../theme/app_dimens.dart';

/// Botones de un mismo diálogo o mensaje: siempre uno al lado del otro.
class ButtonRow extends StatelessWidget {
  const ButtonRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpace.s),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}
