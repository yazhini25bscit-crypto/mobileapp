import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/utils/formatters.dart';

/// Displays citizen bookmark counts and document readiness progress with gradient styling.
class ReadinessProgressCard extends StatelessWidget {
  const ReadinessProgressCard({
    super.key,
    required this.bookmarkedCount,
    required this.totalSchemes,
    required this.universalDone,
    required this.universalTotal,
    required this.onStartEligibilityTap,
    this.isTamil = false,
  });

  final int bookmarkedCount;
  final int totalSchemes;
  final int universalDone;
  final int universalTotal;
  final VoidCallback onStartEligibilityTap;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = Formatters.completionRatio(universalDone, universalTotal);
    final pct = Formatters.completionPercentage(universalDone, universalTotal);

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.cardAccentGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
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
                        isTamil ? 'உங்கள் திட்டத் தயார்நிலை' : 'Your Scheme Readiness',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        isTamil
                            ? '$bookmarkedCount/$totalSchemes சேமிக்கப்பட்டது • ஆவணம் $pct'
                            : '$bookmarkedCount of $totalSchemes schemes bookmarked • Docs $pct ready',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: onStartEligibilityTap,
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: Text(isTamil ? 'தகுதி பார்' : 'Match Me'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
