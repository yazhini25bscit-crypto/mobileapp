import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../models/scheme_example.dart';

/// Displays a concrete real-world citizen example showing how a scheme works.
class ExampleScenarioCard extends StatelessWidget {
  const ExampleScenarioCard({
    super.key,
    required this.example,
    this.schemeName,
    this.onTap,
  });

  final SchemeExample example;
  final String? schemeName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: theme.colorScheme.tertiaryContainer,
                    child: Icon(
                      Icons.person_outline,
                      size: 18,
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          example.personaTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          schemeName != null
                              ? '${example.locationType} • $schemeName'
                              : example.locationType,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(example.scenario, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  'Benefit: ${example.benefitReceived}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Outcome: ${example.outcome}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
