import 'package:material_ui/material_ui.dart';

import '../core/constants/scheme_categories.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../data/scheme_repository.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../providers/language_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/example_scenario_card.dart';
import '../widgets/readiness_progress_card.dart';
import '../widgets/scheme_card.dart';

/// Home dashboard with search bar, notifications, saved schemes preview, categories, and popular schemes.
class GuideHomeScreen extends StatelessWidget {
  const GuideHomeScreen({
    super.key,
    required this.bookmarkProvider,
    required this.checklistProvider,
    required this.languageProvider,
    required this.notificationProvider,
    required this.userName,
    required this.onOpenScheme,
    required this.onOpenCategoryInSearch,
    required this.onOpenSearchTab,
    required this.onOpenSavedTab,
    required this.onOpenEligibilityActivity,
    required this.onOpenCompare,
    required this.onOpenActivityTracker,
    required this.onOpenNotifications,
    required this.onOpenFaq,
  });

  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;
  final LanguageProvider languageProvider;
  final NotificationProvider notificationProvider;
  final String userName;
  final ValueChanged<Scheme> onOpenScheme;
  final ValueChanged<SchemeCategory> onOpenCategoryInSearch;
  final VoidCallback onOpenSearchTab;
  final VoidCallback onOpenSavedTab;
  final VoidCallback onOpenEligibilityActivity;
  final VoidCallback onOpenCompare;
  final VoidCallback onOpenActivityTracker;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenFaq;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final featured = SchemeRepository.featuredSchemes;
    final examples = SchemeRepository.spotlightExamples.take(3).toList();

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          bookmarkProvider,
          checklistProvider,
          languageProvider,
          notificationProvider,
        ]),
        builder: (context, _) {
          final isTamil = languageProvider.isTamil;
          final strings = languageProvider.strings;
          final unread = notificationProvider.unreadCount;
          final savedSchemes = bookmarkProvider.allBookmarks
              .map((b) => SchemeRepository.findById(b.schemeId))
              .whereType<Scheme>()
              .toList();

          return ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.cardAccentGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.appName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        Text(
                          '$userName • ${strings.homeGreeting}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isTamil ? 'மொழி' : 'Switch Language',
                    onPressed: () => languageProvider.setLanguage(
                      isTamil ? AppLanguage.english : AppLanguage.tamil,
                    ),
                    icon: Text(
                      isTamil ? 'EN' : 'த',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: strings.notificationsTitle,
                    onPressed: onOpenNotifications,
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: onOpenSearchTab,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: InputDecorator(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: strings.searchHint,
                  ),
                  child: Text(
                    strings.searchHint,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ReadinessProgressCard(
                bookmarkedCount: bookmarkProvider.totalCount,
                totalSchemes: SchemeRepository.allSchemes.length,
                universalDone: checklistProvider.universalCompletedCount,
                universalTotal: checklistProvider.universalTotalCount,
                onStartEligibilityTap: onOpenEligibilityActivity,
                isTamil: isTamil,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(strings.quickToolsTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _QuickToolChip(
                      icon: Icons.verified_user_outlined,
                      label: strings.eligibilityChecker,
                      onTap: onOpenEligibilityActivity,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _QuickToolChip(
                      icon: Icons.compare_arrows_outlined,
                      label: strings.compareSchemes,
                      onTap: onOpenCompare,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _QuickToolChip(
                      icon: Icons.analytics_outlined,
                      label: strings.activityTracker,
                      onTap: onOpenActivityTracker,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _QuickToolChip(
                      icon: Icons.help_outline,
                      label: strings.helpFaqTitle,
                      onTap: onOpenFaq,
                    ),
                  ],
                ),
              ),
              if (savedSchemes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text(
                      strings.savedSchemesTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onOpenSavedTab,
                      child: Text(isTamil ? 'அனைத்தும்' : 'View All'),
                    ),
                  ],
                ),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: savedSchemes.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, idx) {
                      final s = savedSchemes[idx];
                      return SizedBox(
                        width: 220,
                        child: Card(
                          child: ListTile(
                            leading: Icon(
                              s.category.icon,
                              color: s.category.accentColor,
                            ),
                            title: Text(
                              s.localizedTitle(isTamil),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              s.benefit.localizedHeadline(isTamil),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => onOpenScheme(s),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(strings.categoriesTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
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
                                    category.localizedLabel(isTamil),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    '$count ${count == 1 ? (isTamil ? 'திட்டம்' : 'scheme') : (isTamil ? 'திட்டங்கள்' : 'schemes')}',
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
              Text(
                strings.citizenExamplesTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final item in examples) ...[
                ExampleScenarioCard(
                  example: item.example,
                  schemeName: item.scheme.shortName,
                  onTap: () => onOpenScheme(item.scheme),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(strings.popularSchemes, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              for (final scheme in featured) ...[
                SchemeCard(
                  scheme: scheme,
                  isBookmarked: bookmarkProvider.isBookmarked(scheme.id),
                  bookmarkStatus: bookmarkProvider.entryFor(scheme.id)?.status,
                  completedSteps:
                      checklistProvider.completedStepsForScheme(scheme),
                  personalNote:
                      bookmarkProvider.entryFor(scheme.id)?.personalNote,
                  isTamil: isTamil,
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

class _QuickToolChip extends StatelessWidget {
  const _QuickToolChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
