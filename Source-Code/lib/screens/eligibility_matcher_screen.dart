import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../data/scheme_repository.dart';
import '../models/citizen_profile.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../services/eligibility_service.dart';

/// Guided interactive activity helping citizens discover and bookmark relevant schemes.
class EligibilityMatcherScreen extends StatefulWidget {
  const EligibilityMatcherScreen({
    super.key,
    required this.bookmarkProvider,
    required this.onOpenScheme,
  });

  final BookmarkProvider bookmarkProvider;
  final ValueChanged<Scheme> onOpenScheme;

  @override
  State<EligibilityMatcherScreen> createState() =>
      _EligibilityMatcherScreenState();
}

class _EligibilityMatcherScreenState extends State<EligibilityMatcherScreen> {
  CitizenRole _role = CitizenRole.student;
  IncomeTier _incomeTier = IncomeTier.ews;
  ResidenceArea _residenceArea = ResidenceArea.rural;
  bool _needsFinancialSupport = true;
  bool _needsSkillOrHealth = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = CitizenProfile(
      role: _role,
      incomeTier: _incomeTier,
      residenceArea: _residenceArea,
      needsFinancialSupport: _needsFinancialSupport,
      needsSkillOrHealth: _needsSkillOrHealth,
    );
    final matches =
        EligibilityService.matchSchemes(SchemeRepository.allSchemes, profile);

    return Scaffold(
      appBar: AppBar(title: const Text('Scheme Eligibility Activity')),
      body: ListenableBuilder(
        listenable: widget.bookmarkProvider,
        builder: (context, _) {
          return ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Text(
                'Tell Savevia about your goal',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Pick your profile below to see recommended schemes with clear reasons and one-tap bookmarking.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('1. Citizen Role', style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final role in CitizenRole.values)
                            ChoiceChip(
                              label: Text(role.label),
                              selected: _role == role,
                              onSelected: (_) => setState(() => _role = role),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('2. Household Income Tier',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final tier in IncomeTier.values)
                            ChoiceChip(
                              label: Text(tier.label),
                              selected: _incomeTier == tier,
                              onSelected: (_) =>
                                  setState(() => _incomeTier = tier),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('3. Residence Setting',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final area in ResidenceArea.values)
                            ChoiceChip(
                              label: Text(area.label),
                              selected: _residenceArea == area,
                              onSelected: (_) =>
                                  setState(() => _residenceArea = area),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Prioritize Direct Bank Benefits (DBT)'),
                        value: _needsFinancialSupport,
                        onChanged: (v) =>
                            setState(() => _needsFinancialSupport = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Include Health & Skill Support'),
                        value: _needsSkillOrHealth,
                        onChanged: (v) =>
                            setState(() => _needsSkillOrHealth = v),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Recommended Matches (${matches.length})',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final match in matches) ...[
                _MatchCard(
                  match: match,
                  isBookmarked:
                      widget.bookmarkProvider.isBookmarked(match.scheme.id),
                  onToggleBookmark: () =>
                      widget.bookmarkProvider.toggleBookmark(match.scheme.id),
                  onOpen: () => widget.onOpenScheme(match.scheme),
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

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onOpen,
  });

  final EligibilityMatchResult match;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Text(
                      '${match.score}% Fit',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip:
                        isBookmarked ? 'Remove bookmark' : 'Bookmark match',
                    onPressed: onToggleBookmark,
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_border_outlined,
                      color: isBookmarked ? theme.colorScheme.primary : null,
                    ),
                  ),
                ],
              ),
              Text(match.scheme.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                match.scheme.benefit.headline,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final reason in match.matchReasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(reason, style: theme.textTheme.bodySmall),
                      ),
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
