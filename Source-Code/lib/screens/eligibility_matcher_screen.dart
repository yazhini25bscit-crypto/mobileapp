import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../data/scheme_repository.dart';
import '../models/activity_log.dart';
import '../models/citizen_profile.dart';
import '../models/scheme.dart';
import '../providers/activity_provider.dart';
import '../providers/bookmark_provider.dart';
import '../providers/language_provider.dart';
import '../services/eligibility_service.dart';

/// Interactive Eligibility Checker evaluating Age, Income, Occupation, and State.
class EligibilityMatcherScreen extends StatefulWidget {
  const EligibilityMatcherScreen({
    super.key,
    required this.bookmarkProvider,
    required this.languageProvider,
    required this.activityProvider,
    required this.onOpenScheme,
  });

  final BookmarkProvider bookmarkProvider;
  final LanguageProvider languageProvider;
  final ActivityProvider activityProvider;
  final ValueChanged<Scheme> onOpenScheme;

  @override
  State<EligibilityMatcherScreen> createState() =>
      _EligibilityMatcherScreenState();
}

class _EligibilityMatcherScreenState extends State<EligibilityMatcherScreen> {
  CitizenRole _role = CitizenRole.student;
  IncomeTier _incomeTier = IncomeTier.ews;
  ResidenceArea _residenceArea = ResidenceArea.rural;
  double _age = 22;
  double _annualIncomeLakhs = 2.0;
  String _selectedState = 'Tamil Nadu';
  bool _needsFinancialSupport = true;
  bool _needsSkillOrHealth = true;

  static const List<String> _states = [
    'Tamil Nadu',
    'Kerala',
    'Karnataka',
    'Andhra Pradesh',
    'Maharashtra',
    'Delhi',
    'Other State',
  ];

  @override
  void initState() {
    super.initState();
    widget.activityProvider.logEvent(
      actionType: ActivityActionType.eligibility,
      title: 'Checked scheme eligibility',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = CitizenProfile(
      role: _role,
      incomeTier: _incomeTier,
      residenceArea: _residenceArea,
      age: _age.round(),
      annualIncomeLakhs: _annualIncomeLakhs,
      state: _selectedState,
      needsFinancialSupport: _needsFinancialSupport,
      needsSkillOrHealth: _needsSkillOrHealth,
    );
    final matches =
        EligibilityService.matchSchemes(SchemeRepository.allSchemes, profile);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.bookmarkProvider,
        widget.languageProvider,
      ]),
      builder: (context, _) {
        final isTamil = widget.languageProvider.isTamil;
        final strings = widget.languageProvider.strings;

        return Scaffold(
          appBar: AppBar(title: Text(strings.eligibilityChecker)),
          body: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Text(
                isTamil
                    ? 'வயது, வருமானம், தொழில் மற்றும் மாநில விவரம்'
                    : 'Check eligibility by Age, Income, Occupation & State',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isTamil
                    ? 'உங்கள் விவரங்களைத் தேர்ந்தெடுத்துப் பொருத்தமான திட்டங்களைப் பாருங்கள்.'
                    : 'Adjust your citizen details below to view ranked matching schemes.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${isTamil ? 'வயது' : '1. Age'}: ${_age.round()} ${isTamil ? 'வயது' : 'years'}',
                        style: theme.textTheme.titleSmall,
                      ),
                      Slider(
                        value: _age,
                        min: 5,
                        max: 85,
                        divisions: 80,
                        label: '${_age.round()}',
                        onChanged: (v) => setState(() => _age = v),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${isTamil ? 'ஆண்டு வருமானம்' : '2. Annual Household Income'}: ₹${_annualIncomeLakhs.toStringAsFixed(1)} Lakh',
                        style: theme.textTheme.titleSmall,
                      ),
                      Slider(
                        value: _annualIncomeLakhs,
                        min: 0.5,
                        max: 15.0,
                        divisions: 29,
                        label: '₹${_annualIncomeLakhs.toStringAsFixed(1)}L',
                        onChanged: (v) => setState(() {
                          _annualIncomeLakhs = v;
                          if (v <= 3.0) {
                            _incomeTier = IncomeTier.ews;
                          } else if (v <= 8.0) {
                            _incomeTier = IncomeTier.middle;
                          } else {
                            _incomeTier = IncomeTier.general;
                          }
                        }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        isTamil ? '3. தொழில் / நிலை' : '3. Occupation / Role',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final role in CitizenRole.values)
                            ChoiceChip(
                              label: Text(role.localizedLabel(isTamil)),
                              selected: _role == role,
                              onSelected: (_) => setState(() => _role = role),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedState,
                        decoration: InputDecoration(
                          labelText: isTamil ? '4. மாநிலம்' : '4. State',
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                        items: [
                          for (final s in _states)
                            DropdownMenuItem(value: s, child: Text(s)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedState = v);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        isTamil ? '5. வசிப்பிடம்' : '5. Residence Area',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final area in ResidenceArea.values)
                            ChoiceChip(
                              label: Text(area.localizedLabel(isTamil)),
                              selected: _residenceArea == area,
                              onSelected: (_) =>
                                  setState(() => _residenceArea = area),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          isTamil
                              ? 'நேரடி வங்கி உதவி (DBT) முன்னுரிமை'
                              : 'Prioritize Direct Bank Benefits (DBT)',
                        ),
                        value: _needsFinancialSupport,
                        onChanged: (v) =>
                            setState(() => _needsFinancialSupport = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          isTamil
                              ? 'மருத்துவம் & திறன் உதவி சேர்க்கவும்'
                              : 'Include Health & Skill Support',
                        ),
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
                isTamil
                    ? 'பொருந்தும் திட்டங்கள் (${matches.length})'
                    : 'Recommended Matches (${matches.length})',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final match in matches) ...[
                _MatchCard(
                  match: match,
                  isTamil: isTamil,
                  isBookmarked:
                      widget.bookmarkProvider.isBookmarked(match.scheme.id),
                  onToggleBookmark: () =>
                      widget.bookmarkProvider.toggleBookmark(match.scheme.id),
                  onOpen: () => widget.onOpenScheme(match.scheme),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.isTamil,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onOpen,
  });

  final EligibilityMatchResult match;
  final bool isTamil;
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
                      '${match.score}% ${isTamil ? 'பொருத்தம்' : 'Fit'}',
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
              Text(
                match.scheme.localizedTitle(isTamil),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                match.scheme.benefit.localizedHeadline(isTamil),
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
