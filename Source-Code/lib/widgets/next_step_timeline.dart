import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../models/checklist_item.dart';

/// Interactive numbered step timeline for a government scheme's next steps.
class NextStepTimeline extends StatelessWidget {
  const NextStepTimeline({
    super.key,
    required this.steps,
    required this.completedStepIds,
    required this.onToggleStep,
  });

  final List<ChecklistStep> steps;
  final Set<String> completedStepIds;
  final ValueChanged<String> onToggleStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _StepRow(
            step: steps[i],
            isDone: completedStepIds.contains(steps[i].id),
            onTap: () => onToggleStep(steps[i].id),
            theme: theme,
          ),
          if (i < steps.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.isDone,
    required this.onTap,
    required this.theme,
  });

  final ChecklistStep step;
  final bool isDone;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: isDone,
                onChanged: (_) => onTap(),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDone
                                ? theme.colorScheme.secondaryContainer
                                : theme.colorScheme.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Text(
                            'Step ${step.stepNumber} • ${step.estimatedTime}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isDone
                                  ? theme.colorScheme.onSecondaryContainer
                                  : theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      step.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(step.description, style: theme.textTheme.bodyMedium),
                    if (step.tip != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            size: 16,
                            color: theme.colorScheme.tertiary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'Tip: ${step.tip!}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.tertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
