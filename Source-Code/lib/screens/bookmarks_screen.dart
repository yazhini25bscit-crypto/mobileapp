import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/bookmark_status.dart';
import '../core/theme/app_spacing.dart';
import '../data/scheme_repository.dart';
import '../models/bookmark_entry.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../services/export_service.dart';
import '../widgets/bookmark_note_sheet.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/savevia_header.dart';
import '../widgets/scheme_card.dart';

/// Organizes user-bookmarked schemes by status, pins, personal notes, and export.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({
    super.key,
    required this.bookmarkProvider,
    required this.checklistProvider,
    required this.onOpenScheme,
    required this.onExploreSchemes,
  });

  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;
  final ValueChanged<Scheme> onOpenScheme;
  final VoidCallback onExploreSchemes;

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  BookmarkStatus? _selectedStatus;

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
        ]),
        builder: (context, _) {
          final filteredEntries =
              widget.bookmarkProvider.filterByStatus(_selectedStatus);
          final resolvedItems = <({Scheme scheme, BookmarkEntry entry})>[];
          for (final entry in filteredEntries) {
            final scheme = SchemeRepository.findById(entry.schemeId);
            if (scheme != null) {
              resolvedItems.add((scheme: scheme, entry: entry));
            }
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
                        title: 'Scheme Bookmarks',
                        subtitle:
                            'Organize saved schemes by progress stage and personal reminders.',
                        trailing: resolvedItems.isNotEmpty
                            ? IconButton.filledTonal(
                                tooltip: 'Copy bookmark digest',
                                onPressed: () => _copyDigest(resolvedItems),
                                icon: const Icon(Icons.copy_all_outlined),
                              )
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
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
                        ? 'No schemes bookmarked yet'
                        : 'No bookmarks in this status',
                    message: widget.bookmarkProvider.totalCount == 0
                        ? 'Bookmark schemes from the Guide or Search tabs to track documents, notes, and next steps.'
                        : 'Switch filter tabs or update a bookmark status to see it here.',
                    actionLabel: widget.bookmarkProvider.totalCount == 0
                        ? 'Explore Schemes'
                        : 'Show All Bookmarks',
                    onAction: widget.bookmarkProvider.totalCount == 0
                        ? widget.onExploreSchemes
                        : () => setState(() => _selectedStatus = null),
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
                    separatorBuilder: (_, __) =>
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
                                    .togglePin(item.scheme.id),
                                icon: Icon(
                                  item.entry.isPinned
                                      ? Icons.push_pin
                                      : Icons.push_pin_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  item.entry.isPinned ? 'Pinned' : 'Pin',
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _openNoteEditor(item.scheme, item.entry),
                                icon: const Icon(Icons.edit_note, size: 18),
                                label: const Text('Status & Note'),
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
