import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../models/checklist_item.dart';

/// Interactive tile for checking off universal citizen readiness items.
class RequirementChecklistTile extends StatelessWidget {
  const RequirementChecklistTile({
    super.key,
    required this.item,
    required this.onChanged,
  });

  final ReadinessChecklistItem item;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: CheckboxListTile(
        value: item.isCompleted,
        onChanged: (_) => onChanged(),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        title: Text(
          item.title,
          style: theme.textTheme.titleSmall?.copyWith(
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            color: item.isCompleted
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text(item.subtitle, style: theme.textTheme.bodySmall),
        ),
        secondary: Chip(
          label: Text(item.categoryLabel, style: theme.textTheme.labelMedium),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}
