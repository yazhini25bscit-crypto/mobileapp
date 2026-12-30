import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../core/utils/formatters.dart';
import '../data/scheme_repository.dart';
import '../models/scheme.dart';
import '../providers/activity_provider.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/empty_state_view.dart';

/// Displays bookmarked schemes count, completed checklists, recently viewed schemes, and progress.
class ActivityTrackerScreen extends StatelessWidget {
  const ActivityTrackerScreen({
    super.key,
    required this.activityProvider,
    required this.bookmarkProvider,
    required this.checklistProvider,
    required this.languageProvider,
    required this.onOpenScheme,
  });

  final ActivityProvider activityProvider;
  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;
  final LanguageProvider languageProvider;
  final ValueChanged<Scheme> onOpenScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        activityProvider,
        bookmarkProvider,
        checklistProvider,
        languageProvider,
      ]),
      builder: (context, _) {
        final isTamil = languageProvider.isTamil;
        final strings = languageProvider.strings;
        final recentIds = activityProvider.recentlyViewedSchemeIds;
        final recentSchemes = recentIds
            .map(SchemeRepository.findById)
            .whereType<Scheme>()
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.activityTracker),
            actions: [
              if (activityProvider.history.isNotEmpty)
                TextButton(
                  onPressed: activityProvider.clearHistory,
                  child: Text(isTamil ? 'அழி' : 'Clear'),
                ),
            ],
          ),
          body: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.75,
                children: [
                  _StatTile(
                    label: isTamil ? 'சேமித்த திட்டங்கள்' : 'Bookmarked',
                    value: '${bookmarkProvider.totalCount}',
                    icon: Icons.bookmark_added_outlined,
                    theme: theme,
                  ),
                  _StatTile(
                    label: isTamil ? 'முடித்த ஆவணங்கள்' : 'Docs Ready',
                    value:
                        '${checklistProvider.universalCompletedCount}/${checklistProvider.universalTotalCount}',
                    icon: Icons.fact_check_outlined,
                    theme: theme,
                  ),
                  _StatTile(
                    label: isTamil ? 'முடித்த படிகள்' : 'Steps Done',
                    value: '${checklistProvider.completedStepIds.length}',
                    icon: Icons.task_alt_outlined,
                    theme: theme,
                  ),
                  _StatTile(
                    label: isTamil ? 'பார்த்த திட்டங்கள்' : 'Recently Viewed',
                    value: '${recentSchemes.length}',
                    icon: Icons.visibility_outlined,
                    theme: theme,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                isTamil ? 'சமீபத்தில் பார்த்த திட்டங்கள்' : 'Recently Viewed Schemes',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (recentSchemes.isEmpty)
                Card(
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Text(
                      isTamil
                          ? 'நீங்கள் பார்க்கும் திட்டங்கள் இங்கே காண்பிக்கப்படும்.'
                          : 'Schemes you open will appear here for quick return.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                for (final scheme in recentSchemes) ...[
                  Card(
                    child: ListTile(
                      leading: Icon(
                        scheme.category.icon,
                        color: scheme.category.accentColor,
                      ),
                      title: Text(scheme.localizedTitle(isTamil)),
                      subtitle: Text(scheme.benefit.localizedHeadline(isTamil)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => onOpenScheme(scheme),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              const SizedBox(height: AppSpacing.xl),
              Text(
                isTamil ? 'செயல்பாட்டு வரலாறு' : 'Activity History',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (activityProvider.history.isEmpty)
                EmptyStateView(
                  icon: Icons.history_outlined,
                  title: isTamil ? 'செயல்பாடு இல்லை' : 'No recent activity yet',
                  message: isTamil
                      ? 'திட்டங்களைப் பார்ப்பது அல்லது சரிபார்ப்புப் படிகளை முடிப்பது இங்கே பதிவு செய்யப்படும்.'
                      : 'Viewing schemes, bookmarking, and checking steps will appear here.',
                )
              else
                for (final entry in activityProvider.history) ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.history_toggle_off),
                      title: Text(
                        isTamil ? entry.actionType.labelTa : entry.actionType.label,
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(entry.title),
                      trailing: Text(
                        Formatters.shortDate(entry.createdAt),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.theme,
  });

  final String label;
  final String value;
  final IconData icon;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const Spacer(),
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
