import 'package:flutter/widgets.dart';

import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// Número grande con su unidad pequeña al lado. Se encoge si no cabe.
class MetricText extends StatelessWidget {
  const MetricText({
    super.key,
    required this.value,
    required this.unit,
    this.style = AppTextStyles.metric,
  });

  final String value;
  final String unit;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(value, style: style, maxLines: 1, softWrap: false),
          const SizedBox(width: AppSpace.xs),
          Text(unit, style: AppTextStyles.unit, maxLines: 1, softWrap: false),
        ],
      ),
    );
  }
}
