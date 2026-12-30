import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../core/utils/formatters.dart';

/// Displays citizen bookmark counts and document readiness progress.
class ReadinessProgressCard extends StatelessWidget {
  const ReadinessProgressCard({
    super.key,
    required this.bookmarkedCount,
    required this.totalSchemes,
    required this.universalDone,
    required this.universalTotal,
    required this.onStartEligibilityTap,
  });

  final int bookmarkedCount;
  final int totalSchemes;
  final int universalDone;
  final int universalTotal;
  final VoidCallback onStartEligibilityTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = Formatters.completionRatio(universalDone, universalTotal);
    final pct = Formatters.completionPercentage(universalDone, universalTotal);

    return Card(
      color: theme.colorScheme.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Scheme Readiness',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$bookmarkedCount of $totalSchemes schemes bookmarked • Docs $pct ready',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: onStartEligibilityTap,
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('Match Me'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor:
                    theme.colorScheme.onPrimary.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.secondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
