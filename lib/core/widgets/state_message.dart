import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'button_row.dart';
import 'primary_button.dart';

/// Acción de un [StateMessage].
class StateAction {
  const StateAction(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;
}

/// Estados vacío y error, con botones opcionales uno al lado del otro.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
    this.color = AppColors.textSecondary,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<StateAction> actions;
  final Color color;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: AppSize.iconLarge),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      message!,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (footer != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    footer!,
                  ],
                ],
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: AppSpace.m),
          ButtonRow(
            children: [
              for (final action in actions)
                PrimaryButton(label: action.label, onPressed: action.onPressed),
            ],
          ),
        ],
      ],
    );
  }
}
