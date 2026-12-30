import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/bookmark_status.dart';
import '../core/theme/app_spacing.dart';
import '../models/scheme.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../services/export_service.dart';
import '../widgets/bookmark_note_sheet.dart';
import '../widgets/example_scenario_card.dart';
import '../widgets/info_callout_banner.dart';
import '../widgets/next_step_timeline.dart';

/// Detailed digital guide for a single government scheme: overview, rules, examples, and checklist.
class SchemeDetailScreen extends StatelessWidget {
  const SchemeDetailScreen({
    super.key,
    required this.scheme,
    required this.bookmarkProvider,
    required this.checklistProvider,
  });

  final Scheme scheme;
  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;

  void _openNoteSheet(BuildContext context) {
    final existing = bookmarkProvider.entryFor(scheme.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => BookmarkNoteSheet(
        schemeTitle: scheme.title,
        initialStatus: existing?.status ?? BookmarkStatus.shortlisted,
        initialNote: existing?.personalNote ?? '',
        onSave: (status, note) async {
          await bookmarkProvider.updateStatus(scheme.id, status);
          await bookmarkProvider.updateNote(scheme.id, note);
        },
      ),
    );
  }

  Future<void> _copySummary(BuildContext context) async {
    final summary = ExportService.formatSchemeReadinessSummary(
      scheme: scheme,
      bookmark: bookmarkProvider.entryFor(scheme.id),
      completedStepIds: checklistProvider.completedStepIds,
    );
    await Clipboard.setData(ClipboardData(text: summary));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Scheme guide & checklist copied.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 4,
      child: ListenableBuilder(
        listenable: Listenable.merge([bookmarkProvider, checklistProvider]),
        builder: (context, _) {
          final bookmark = bookmarkProvider.entryFor(scheme.id);
          final isBookmarked = bookmark != null;

          return Scaffold(
            appBar: AppBar(
              title: Text(scheme.shortName),
              actions: [
                IconButton(
                  tooltip: 'Copy scheme readiness summary',
                  onPressed: () => _copySummary(context),
                  icon: const Icon(Icons.copy_outlined),
                ),
                IconButton(
                  tooltip: 'Status & personal note',
                  onPressed: () => _openNoteSheet(context),
                  icon: const Icon(Icons.edit_note_outlined),
                ),
                IconButton(
                  tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark scheme',
                  onPressed: () => bookmarkProvider.toggleBookmark(scheme.id),
                  icon: Icon(
                    isBookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_border_outlined,
                    color: isBookmarked ? theme.colorScheme.primary : null,
                  ),
                ),
              ],
              bottom: const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Overview'),
                  Tab(text: 'Requirements'),
                  Tab(text: 'Examples'),
                  Tab(text: 'Next Steps'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _OverviewTab(
                  scheme: scheme,
                  status: bookmark?.status,
                  personalNote: bookmark?.personalNote,
                  onEditNote: () => _openNoteSheet(context),
                ),
                _RequirementsTab(scheme: scheme),
                _ExamplesTab(scheme: scheme),
                _NextStepsTab(
                  scheme: scheme,
                  completedStepIds: checklistProvider.completedStepIds,
                  onToggleStep: checklistProvider.toggleStep,
                  onResetSteps: () => checklistProvider.resetSchemeSteps(scheme),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.scheme,
    required this.status,
    required this.personalNote,
    required this.onEditNote,
  });

  final Scheme scheme;
  final BookmarkStatus? status;
  final String? personalNote;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Chip(
              avatar: Icon(
                scheme.category.icon,
                size: 16,
                color: scheme.category.accentColor,
              ),
              label: Text(scheme.category.label),
            ),
            Chip(label: Text(scheme.applicationChannel.label)),
            if (status != null)
              Chip(
                avatar: Icon(status!.icon, size: 16, color: status!.color),
                label: Text(status!.label),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(scheme.title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(scheme.ministry, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.md),
        InfoCalloutBanner(
          icon: Icons.verified_outlined,
          title: scheme.benefit.benefitType,
          body:
              '${scheme.benefit.headline}\nDisbursement: ${scheme.benefit.disbursementMode}',
        ),
        const SizedBox(height: AppSpacing.md),
        Text('About This Scheme', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(scheme.summary, style: theme.textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(
                  label: 'Official Portal',
                  value: scheme.officialPortalLabel,
                ),
                const Divider(height: AppSpacing.lg),
                _DetailRow(
                  label: 'Processing Window',
                  value: scheme.processingWindow,
                ),
                const Divider(height: AppSpacing.lg),
                _DetailRow(
                  label: 'Timeline Note',
                  value: scheme.deadlineNote,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: ListTile(
            leading: const Icon(Icons.sticky_note_2_outlined),
            title: const Text('Personal Bookmark Note'),
            subtitle: Text(
              (personalNote != null && personalNote!.trim().isNotEmpty)
                  ? personalNote!
                  : 'Tap to add your own reminder, office visit date, or document status.',
            ),
            trailing: const Icon(Icons.edit_outlined),
            onTap: onEditNote,
          ),
        ),
      ],
    );
  }
}

class _RequirementsTab extends StatelessWidget {
  const _RequirementsTab({required this.scheme});

  final Scheme scheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text('Eligibility Criteria', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        for (final rule in scheme.eligibilityRules) ...[
          Card(
            child: ListTile(
              leading: Icon(
                rule.isMandatory
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
                color: theme.colorScheme.secondary,
              ),
              title: Text(rule.label, style: theme.textTheme.titleSmall),
              subtitle: Text(rule.requirement),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text('Required Documents', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              children: [
                for (final doc in scheme.requiredDocuments)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(doc, style: theme.textTheme.bodyLarge),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (scheme.commonPitfalls.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          InfoCalloutBanner(
            icon: Icons.warning_amber_outlined,
            title: 'Common Mistakes to Avoid',
            body: scheme.commonPitfalls.map((p) => '• $p').join('\n'),
            isWarning: true,
          ),
        ],
      ],
    );
  }
}

class _ExamplesTab extends StatelessWidget {
  const _ExamplesTab({required this.scheme});

  final Scheme scheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text('Clear Real-Life Examples', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Illustrative citizen journeys showing eligibility and expected benefit.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final example in scheme.examples) ...[
          ExampleScenarioCard(example: example),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _NextStepsTab extends StatelessWidget {
  const _NextStepsTab({
    required this.scheme,
    required this.completedStepIds,
    required this.onToggleStep,
    required this.onResetSteps,
  });

  final Scheme scheme;
  final Set<String> completedStepIds;
  final ValueChanged<String> onToggleStep;
  final VoidCallback onResetSteps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Actionable Next Steps',
                style: theme.textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: onResetSteps,
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Check off each action as you complete it for ${scheme.shortName}.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        NextStepTimeline(
          steps: scheme.nextSteps,
          completedStepIds: completedStepIds,
          onToggleStep: onToggleStep,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
