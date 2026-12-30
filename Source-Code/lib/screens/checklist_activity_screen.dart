import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../core/utils/formatters.dart';
import '../data/scheme_repository.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/next_step_timeline.dart';
import '../widgets/requirement_checklist_tile.dart';
import '../widgets/savevia_header.dart';

/// Actionable checklist hub combining universal citizen readiness and bookmarked scheme steps.
class ChecklistActivityScreen extends StatelessWidget {
  const ChecklistActivityScreen({
    super.key,
    required this.checklistProvider,
    required this.bookmarkProvider,
    required this.onOpenScheme,
  });

  final ChecklistProvider checklistProvider;
  final BookmarkProvider bookmarkProvider;
  final ValueChanged<Scheme> onOpenScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([checklistProvider, bookmarkProvider]),
        builder: (context, _) {
          final universal = checklistProvider.universalItems;
          final doneCount = checklistProvider.universalCompletedCount;
          final totalCount = checklistProvider.universalTotalCount;
          final bookmarkedSchemes = bookmarkProvider.allBookmarks
              .map((entry) => SchemeRepository.findById(entry.schemeId))
              .whereType<Scheme>()
              .toList();

          return ListView(
            padding: AppSpacing.pagePadding,
            children: [
              const SaveviaHeader(
                title: 'Actionable Checklist',
                subtitle:
                    'Prepare essential citizen proofs once, then finish each scheme’s steps.',
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Universal Document Readiness',
                            style: theme.textTheme.titleMedium,
                          ),
                          const Spacer(),
                          Text(
                            '$doneCount/$totalCount (${Formatters.completionPercentage(doneCount, totalCount)})',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusSm),
                        child: LinearProgressIndicator(
                          value:
                              Formatters.completionRatio(doneCount, totalCount),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final item in universal) ...[
                RequirementChecklistTile(
                  item: item,
                  onChanged: () =>
                      checklistProvider.toggleUniversalItem(item.id),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Bookmarked Scheme Action Plans',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Interactive step-by-step next steps for your saved schemes.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              if (bookmarkedSchemes.isEmpty)
                const EmptyStateView(
                  icon: Icons.checklist_rtl_outlined,
                  title: 'No bookmarked scheme plans yet',
                  message:
                      'Bookmark any scheme to track its application steps directly here.',
                )
              else
                for (final scheme in bookmarkedSchemes) ...[
                  _SchemeChecklistExpansion(
                    scheme: scheme,
                    checklistProvider: checklistProvider,
                    onOpenScheme: () => onOpenScheme(scheme),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _SchemeChecklistExpansion extends StatelessWidget {
  const _SchemeChecklistExpansion({
    required this.scheme,
    required this.checklistProvider,
    required this.onOpenScheme,
  });

  final Scheme scheme;
  final ChecklistProvider checklistProvider;
  final VoidCallback onOpenScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = checklistProvider.completedStepsForScheme(scheme);
    final total = scheme.nextSteps.length;

    return Card(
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
                      Text(scheme.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$done of $total steps completed • ${scheme.officialPortalLabel}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onOpenScheme,
                  child: const Text('Guide'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            NextStepTimeline(
              steps: scheme.nextSteps,
              completedStepIds: checklistProvider.completedStepIds,
              onToggleStep: checklistProvider.toggleStep,
            ),
          ],
        ),
      ),
    );
  }
}
