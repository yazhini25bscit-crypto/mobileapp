import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/bookmark_status.dart';
import '../core/constants/scheme_categories.dart';
import '../core/theme/app_spacing.dart';
import '../data/scheme_repository.dart';
import '../models/bookmark_entry.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../providers/language_provider.dart';
import '../services/export_service.dart';
import '../widgets/bookmark_note_sheet.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/savevia_header.dart';
import '../widgets/scheme_card.dart';

/// Saved Schemes page with search, status/category filters, compare action, and remove option.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({
    super.key,
    required this.bookmarkProvider,
    required this.checklistProvider,
    required this.languageProvider,
    required this.onOpenScheme,
    required this.onExploreSchemes,
    required this.onOpenCompare,
  });

  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;
  final LanguageProvider languageProvider;
  final ValueChanged<Scheme> onOpenScheme;
  final VoidCallback onExploreSchemes;
  final VoidCallback onOpenCompare;

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  BookmarkStatus? _selectedStatus;
  SchemeCategory? _selectedCategory;
  String _savedSearch = '';

  void _openNoteEditor(Scheme scheme, BookmarkEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => BookmarkNoteSheet(
        schemeTitle: scheme.title,
        initialStatus: entry.status,
        initialNote: entry.personalNote,
        onSave: (status, note) async {
          await widget.bookmarkProvider.updateStatus(scheme.id, status);
          await widget.bookmarkProvider.updateNote(scheme.id, note);
        },
      ),
    );
  }

  Future<void> _copyDigest(
    List<({Scheme scheme, BookmarkEntry entry})> items,
  ) async {
    final text = ExportService.formatBookmarksDigest(
      items: items,
      completedStepIds: widget.checklistProvider.completedStepIds,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bookmark readiness summary copied to clipboard.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.bookmarkProvider,
          widget.checklistProvider,
          widget.languageProvider,
        ]),
        builder: (context, _) {
          final isTamil = widget.languageProvider.isTamil;
          final strings = widget.languageProvider.strings;
          final filteredEntries =
              widget.bookmarkProvider.filterByStatus(_selectedStatus);
          final resolvedItems = <({Scheme scheme, BookmarkEntry entry})>[];
          final qLower = _savedSearch.trim().toLowerCase();

          for (final entry in filteredEntries) {
            final scheme = SchemeRepository.findById(entry.schemeId);
            if (scheme == null) continue;
            if (_selectedCategory != null &&
                scheme.category != _selectedCategory) {
              continue;
            }
            if (qLower.isNotEmpty &&
                !scheme.searchableText.toLowerCase().contains(qLower) &&
                !entry.personalNote.toLowerCase().contains(qLower)) {
              continue;
            }
            resolvedItems.add((scheme: scheme, entry: entry));
          }

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: AppSpacing.pagePadding,
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SaveviaHeader(
                        title: strings.savedSchemesTitle,
                        subtitle: isTamil
                            ? 'சேமிக்கப்பட்ட திட்டங்களை நிலை வாரியாக ஒழுங்கமைக்கவும்.'
                            : 'Search, filter, compare, and organize saved schemes.',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton.filledTonal(
                              tooltip: strings.compareSchemes,
                              onPressed: widget.onOpenCompare,
                              icon: const Icon(Icons.compare_arrows_outlined),
                            ),
                            if (resolvedItems.isNotEmpty) ...[
                              const SizedBox(width: AppSpacing.xs),
                              IconButton.filledTonal(
                                tooltip: 'Copy bookmark digest',
                                onPressed: () => _copyDigest(resolvedItems),
                                icon: const Icon(Icons.copy_all_outlined),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (widget.bookmarkProvider.totalCount > 0) ...[
                        TextField(
                          onChanged: (v) => setState(() => _savedSearch = v),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: isTamil
                                ? 'சேமித்த திட்டங்களில் தேடு...'
                                : 'Search inside saved schemes...',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(right: AppSpacing.sm),
                              child: FilterChip(
                                label: Text(
                                  'All (${widget.bookmarkProvider.totalCount})',
                                ),
                                selected: _selectedStatus == null,
                                onSelected: (_) =>
                                    setState(() => _selectedStatus = null),
                              ),
                            ),
                            for (final status in BookmarkStatus.values)
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: AppSpacing.sm),
                                child: FilterChip(
                                  avatar: Icon(
                                    status.icon,
                                    size: 16,
                                    color: status.color,
                                  ),
                                  label: Text(
                                    '${status.label} (${widget.bookmarkProvider.countByStatus(status)})',
                                  ),
                                  selected: _selectedStatus == status,
                                  onSelected: (_) => setState(() {
                                    _selectedStatus =
                                        _selectedStatus == status ? null : status;
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (widget.bookmarkProvider.totalCount > 0) ...[
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (final cat in SchemeCategory.values)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      right: AppSpacing.xs),
                                  child: ChoiceChip(
                                    label: Text(cat.localizedLabel(isTamil)),
                                    selected: _selectedCategory == cat,
                                    onSelected: (_) => setState(() {
                                      _selectedCategory =
                                          _selectedCategory == cat ? null : cat;
                                    }),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (resolvedItems.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.bookmarks_outlined,
                    title: widget.bookmarkProvider.totalCount == 0
                        ? (isTamil
                            ? 'சேமிக்கப்பட்ட திட்டம் இல்லை'
                            : 'No schemes bookmarked yet')
                        : (isTamil
                            ? 'பொருந்தும் புக்மார்க் இல்லை'
                            : 'No matching saved schemes'),
                    message: widget.bookmarkProvider.totalCount == 0
                        ? (isTamil
                            ? 'ஆவணங்கள் மற்றும் குறிப்புகளைக் கண்காணிக்க திட்டங்களைச் சேமிக்கவும்.'
                            : 'Bookmark schemes from Home or Search to track documents, notes, and next steps.')
                        : (isTamil
                            ? 'தேடல் அல்லது நிலை வடிப்பான்களை மாற்றவும்.'
                            : 'Adjust your saved search or status/category filter.'),
                    actionLabel: widget.bookmarkProvider.totalCount == 0
                        ? (isTamil ? 'திட்டங்களைப் பார்' : 'Explore Schemes')
                        : (isTamil ? 'அனைத்தையும் காட்டு' : 'Clear Filters'),
                    onAction: widget.bookmarkProvider.totalCount == 0
                        ? widget.onExploreSchemes
                        : () => setState(() {
                              _selectedStatus = null;
                              _selectedCategory = null;
                              _savedSearch = '';
                            }),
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
                    itemCount: resolvedItems.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final item = resolvedItems[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SchemeCard(
                            scheme: item.scheme,
                            isBookmarked: true,
                            bookmarkStatus: item.entry.status,
                            completedSteps: widget.checklistProvider
                                .completedStepsForScheme(item.scheme),
                            personalNote: item.entry.personalNote,
                            isTamil: isTamil,
                            onTap: () => widget.onOpenScheme(item.scheme),
                            onToggleBookmark: () => widget.bookmarkProvider
                                .toggleBookmark(item.scheme.id),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () => widget.bookmarkProvider
                                    .toggleBookmark(item.scheme.id),
                                icon: const Icon(Icons.delete_outline, size: 16),
                                label: Text(isTamil ? 'நீக்கு' : 'Remove'),
                              ),
                              TextButton.icon(
                                onPressed: () => widget.bookmarkProvider
                                    .togglePin(item.scheme.id),
                                icon: Icon(
                                  item.entry.isPinned
                                      ? Icons.push_pin
                                      : Icons.push_pin_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  item.entry.isPinned
                                      ? (isTamil ? 'பின் செய்யப்பட்டது' : 'Pinned')
                                      : (isTamil ? 'பின் செய்' : 'Pin'),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _openNoteEditor(item.scheme, item.entry),
                                icon: const Icon(Icons.edit_note, size: 18),
                                label: Text(isTamil ? 'நிலை & குறிப்பு' : 'Status & Note'),
                              ),
                            ],
                          ),
                        ],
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
