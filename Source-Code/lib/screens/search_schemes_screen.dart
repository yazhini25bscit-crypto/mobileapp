import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../core/utils/formatters.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../providers/language_provider.dart';
import '../providers/search_filter_provider.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/savevia_header.dart';
import '../widgets/scheme_card.dart';

/// Searchable scheme catalog by scheme name, category, department, and keywords.
class SearchSchemesScreen extends StatefulWidget {
  const SearchSchemesScreen({
    super.key,
    required this.searchProvider,
    required this.bookmarkProvider,
    required this.checklistProvider,
    required this.languageProvider,
    required this.onOpenScheme,
  });

  final SearchFilterProvider searchProvider;
  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;
  final LanguageProvider languageProvider;
  final ValueChanged<Scheme> onOpenScheme;

  @override
  State<SearchSchemesScreen> createState() => _SearchSchemesScreenState();
}

class _SearchSchemesScreenState extends State<SearchSchemesScreen> {
  late TextEditingController _queryController;

  @override
  void initState() {
    super.initState();
    _queryController =
        TextEditingController(text: widget.searchProvider.criteria.query);
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _applySearchTerm(String term) {
    _queryController.text = term;
    _queryController.selection = TextSelection.fromPosition(
      TextPosition(offset: term.length),
    );
    widget.searchProvider.setQuery(term);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.searchProvider,
          widget.bookmarkProvider,
          widget.checklistProvider,
          widget.languageProvider,
        ]),
        builder: (context, _) {
          final isTamil = widget.languageProvider.isTamil;
          final strings = widget.languageProvider.strings;
          final criteria = widget.searchProvider.criteria;
          final results = widget.searchProvider.filteredSchemes;
          final recent = widget.searchProvider.recentSearches;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: AppSpacing.pagePadding,
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SaveviaHeader(
                        title: strings.navSearch,
                        subtitle: strings.searchHint,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _queryController,
                        textInputAction: TextInputAction.search,
                        onChanged: widget.searchProvider.setQuery,
                        onSubmitted: widget.searchProvider.recordSearch,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: strings.searchHint,
                          suffixIcon: criteria.query.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () => _applySearchTerm(''),
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                        ),
                      ),
                      if (recent.isNotEmpty && criteria.query.isEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final term in recent)
                              InputChip(
                                label: Text(term),
                                onPressed: () => _applySearchTerm(term),
                                onDeleted: () =>
                                    widget.searchProvider.removeRecentSearch(term),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      CategoryFilterChips(
                        selectedCategory: criteria.category,
                        onSelected: widget.searchProvider.selectCategoryExplicit,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final channel in ApplicationChannel.values)
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: AppSpacing.sm),
                                child: ChoiceChip(
                                  label: Text(channel.localizedLabel(isTamil)),
                                  selected: criteria.channel == channel,
                                  onSelected: (_) =>
                                      widget.searchProvider.setChannel(channel),
                                ),
                              ),
                            if (criteria.hasActiveFilters)
                              TextButton.icon(
                                onPressed: () {
                                  _applySearchTerm('');
                                  widget.searchProvider.clearFilters();
                                },
                                icon: const Icon(Icons.refresh, size: 16),
                                label: Text(isTamil ? 'மீட்டமை' : 'Reset'),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        isTamil
                            ? '${results.length} திட்டங்கள்'
                            : 'Showing ${Formatters.pluralize(results.length, 'scheme')}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
              if (results.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.search_off_outlined,
                    title: isTamil
                        ? 'பொருத்தமான திட்டம் இல்லை'
                        : 'No matching schemes found',
                    message: isTamil
                        ? 'வேறு முக்கியச் சொற்கள் அல்லது வடிப்பான்களை மாற்றவும்.'
                        : 'Try broader keywords like "Aadhaar", "housing", or reset your active filters.',
                    actionLabel: isTamil ? 'மீட்டமை' : 'Reset All Filters',
                    onAction: () {
                      _applySearchTerm('');
                      widget.searchProvider.clearFilters();
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final scheme = results[index];
                      final entry = widget.bookmarkProvider.entryFor(scheme.id);
                      return SchemeCard(
                        scheme: scheme,
                        isBookmarked: entry != null,
                        bookmarkStatus: entry?.status,
                        completedSteps: widget.checklistProvider
                            .completedStepsForScheme(scheme),
                        personalNote: entry?.personalNote,
                        isTamil: isTamil,
                        onTap: () {
                          if (_queryController.text.trim().isNotEmpty) {
                            widget.searchProvider
                                .recordSearch(_queryController.text);
                          }
                          widget.onOpenScheme(scheme);
                        },
                        onToggleBookmark: () =>
                            widget.bookmarkProvider.toggleBookmark(scheme.id),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
