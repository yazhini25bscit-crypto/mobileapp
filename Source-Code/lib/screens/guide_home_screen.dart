import 'package:material_ui/material_ui.dart';

import '../core/constants/scheme_categories.dart';
import '../core/theme/app_spacing.dart';
import '../data/scheme_repository.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../widgets/example_scenario_card.dart';
import '../widgets/readiness_progress_card.dart';
import '../widgets/savevia_header.dart';
import '../widgets/scheme_card.dart';

/// Main digital guide tab showing readiness, categories, examples, and featured schemes.
class GuideHomeScreen extends StatelessWidget {
  const GuideHomeScreen({
    super.key,
    required this.bookmarkProvider,
    required this.checklistProvider,
    required this.onOpenScheme,
    required this.onOpenCategoryInSearch,
    required this.onOpenEligibilityActivity,
  });

  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;
  final ValueChanged<Scheme> onOpenScheme;
  final ValueChanged<SchemeCategory> onOpenCategoryInSearch;
  final VoidCallback onOpenEligibilityActivity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final featured = SchemeRepository.featuredSchemes;
    final examples = SchemeRepository.spotlightExamples.take(4).toList();

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([bookmarkProvider, checklistProvider]),
        builder: (context, _) {
          return ListView(
            padding: AppSpacing.pagePadding,
            children: [
              const SaveviaHeader(
                title: 'Scheme Bookmark Guide',
                subtitle:
                    'Clear eligibility details, citizen examples, and next-step checklists.',
              ),
              const SizedBox(height: AppSpacing.lg),
              ReadinessProgressCard(
                bookmarkedCount: bookmarkProvider.totalCount,
                totalSchemes: SchemeRepository.allSchemes.length,
                universalDone: checklistProvider.universalCompletedCount,
                universalTotal: checklistProvider.universalTotalCount,
                onStartEligibilityTap: onOpenEligibilityActivity,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Browse by Service Area', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Tap any category to filter searchable schemes.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: SchemeCategory.values.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 2.15,
                ),
                itemBuilder: (context, index) {
                  final category = SchemeCategory.values[index];
                  final count = SchemeRepository.countByCategory(category);
                  return Card(
                    child: InkWell(
                      onTap: () => onOpenCategoryInSearch(category),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor:
                                  category.accentColor.withValues(alpha: 0.14),
                              child: Icon(
                                category.icon,
                                size: 18,
                                color: category.accentColor,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    '$count ${count == 1 ? 'scheme' : 'schemes'}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Clear Citizen Examples', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'See how citizens qualify and complete next steps in real life.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final item in examples) ...[
                ExampleScenarioCard(
                  example: item.example,
                  schemeName: item.scheme.shortName,
                  onTap: () => onOpenScheme(item.scheme),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text('Essential Schemes', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'High-impact schemes ready to review and bookmark.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final scheme in featured) ...[
                SchemeCard(
                  scheme: scheme,
                  isBookmarked: bookmarkProvider.isBookmarked(scheme.id),
                  bookmarkStatus: bookmarkProvider.entryFor(scheme.id)?.status,
                  completedSteps:
                      checklistProvider.completedStepsForScheme(scheme),
                  personalNote:
                      bookmarkProvider.entryFor(scheme.id)?.personalNote,
                  onTap: () => onOpenScheme(scheme),
                  onToggleBookmark: () =>
                      bookmarkProvider.toggleBookmark(scheme.id),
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
