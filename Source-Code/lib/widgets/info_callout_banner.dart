import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';

/// Highlighted guidance or pitfall callout banner inside scheme details.
class InfoCalloutBanner extends StatelessWidget {
  const InfoCalloutBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.isWarning = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = isWarning
        ? theme.colorScheme.tertiaryContainer.withValues(alpha: 0.5)
        : theme.colorScheme.primaryContainer.withValues(alpha: 0.5);
    final fgColor = isWarning
        ? theme.colorScheme.onTertiaryContainer
        : theme.colorScheme.onPrimaryContainer;

    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: fgColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(color: fgColor),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(color: fgColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
