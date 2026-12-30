import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../core/utils/formatters.dart';
import '../data/scheme_repository.dart';
import '../models/activity_log.dart';
import '../models/scheme.dart';
import '../providers/activity_provider.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/next_step_timeline.dart';
import '../widgets/requirement_checklist_tile.dart';
import '../widgets/savevia_header.dart';

/// Actionable checklist hub combining universal document readiness and bookmarked scheme steps.
class ChecklistActivityScreen extends StatelessWidget {
  const ChecklistActivityScreen({
    super.key,
    required this.checklistProvider,
    required this.bookmarkProvider,
    required this.languageProvider,
    required this.activityProvider,
    required this.onOpenScheme,
  });

  final ChecklistProvider checklistProvider;
  final BookmarkProvider bookmarkProvider;
  final LanguageProvider languageProvider;
  final ActivityProvider activityProvider;
  final ValueChanged<Scheme> onOpenScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          checklistProvider,
          bookmarkProvider,
          languageProvider,
        ]),
        builder: (context, _) {
          final isTamil = languageProvider.isTamil;
          final strings = languageProvider.strings;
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
              SaveviaHeader(
                title: strings.navChecklist,
                subtitle: isTamil
                    ? 'பொதுவான ஆவணங்களைத் தயார் செய்து, திட்டப் படிகளை முடிக்கவும்.'
                    : 'Prepare essential citizen proofs once, then finish each scheme’s steps.',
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
                            isTamil
                                ? 'பொது ஆவணத் தயார்நிலை'
                                : 'Universal Document Readiness',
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
                  onChanged: () {
                    checklistProvider.toggleUniversalItem(item.id);
                    activityProvider.logEvent(
                      actionType: ActivityActionType.checklist,
                      title: item.title,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(
                isTamil
                    ? 'சேமிக்கப்பட்ட திட்டச் செயல்பாடுகள்'
                    : 'Bookmarked Scheme Action Plans',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isTamil
                    ? 'சேமித்த திட்டங்களின் விண்ணப்பப் படிகளை இங்கே சரிபார்க்கவும்.'
                    : 'Interactive step-by-step next steps for your saved schemes.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              if (bookmarkedSchemes.isEmpty)
                EmptyStateView(
                  icon: Icons.checklist_rtl_outlined,
                  title: isTamil
                      ? 'சேமித்த திட்டப் படிகள் இல்லை'
                      : 'No bookmarked scheme plans yet',
                  message: isTamil
                      ? 'விண்ணப்பப் படிகளைக் கண்காணிக்க ஏதேனும் திட்டத்தை புக்மார்க் செய்யவும்.'
                      : 'Bookmark any scheme to track its application steps directly here.',
                )
              else
                for (final scheme in bookmarkedSchemes) ...[
                  _SchemeChecklistExpansion(
                    scheme: scheme,
                    isTamil: isTamil,
                    checklistProvider: checklistProvider,
                    activityProvider: activityProvider,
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
    required this.isTamil,
    required this.checklistProvider,
    required this.activityProvider,
    required this.onOpenScheme,
  });

  final Scheme scheme;
  final bool isTamil;
  final ChecklistProvider checklistProvider;
  final ActivityProvider activityProvider;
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
                      Text(
                        scheme.localizedTitle(isTamil),
                        style: theme.textTheme.titleMedium,
                      ),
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
                  child: Text(isTamil ? 'வழிகாட்டி' : 'Guide'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            NextStepTimeline(
              steps: scheme.nextSteps,
              completedStepIds: checklistProvider.completedStepIds,
              onToggleStep: (stepId) {
                checklistProvider.toggleStep(stepId);
                activityProvider.logEvent(
                  actionType: ActivityActionType.checklist,
                  title: '${scheme.shortName}: step updated',
                  schemeId: scheme.id,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
