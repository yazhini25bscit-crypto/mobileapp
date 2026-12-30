import 'package:material_ui/material_ui.dart';

import '../core/constants/scheme_categories.dart';
import '../core/theme/app_spacing.dart';

/// Horizontal scrollable category filter chips for exploring or filtering schemes.
class CategoryFilterChips extends StatelessWidget {
  const CategoryFilterChips({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  final SchemeCategory? selectedCategory;
  final ValueChanged<SchemeCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilterChip(
              label: const Text('All Schemes'),
              selected: selectedCategory == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final category in SchemeCategory.values)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: FilterChip(
                avatar: Icon(
                  category.icon,
                  size: 16,
                  color: selectedCategory == category
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : category.accentColor,
                ),
                label: Text(category.label),
                selected: selectedCategory == category,
                onSelected: (_) => onSelected(category),
              ),
            ),
        ],
      ),
    );
  }
}
