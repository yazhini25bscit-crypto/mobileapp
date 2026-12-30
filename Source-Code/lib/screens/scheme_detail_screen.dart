import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/bookmark_status.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_spacing.dart';
import '../models/activity_log.dart';
import '../models/scheme.dart';
import '../providers/activity_provider.dart';
import '../providers/bookmark_provider.dart';
import '../providers/checklist_provider.dart';
import '../providers/language_provider.dart';
import '../services/export_service.dart';
import '../widgets/bookmark_note_sheet.dart';
import '../widgets/example_scenario_card.dart';
import '../widgets/info_callout_banner.dart';
import '../widgets/next_step_timeline.dart';

/// Detailed digital guide for a scheme: benefits, eligibility, docs, official links, dates, examples, and checklist.
class SchemeDetailScreen extends StatefulWidget {
  const SchemeDetailScreen({
    super.key,
    required this.scheme,
    required this.bookmarkProvider,
    required this.checklistProvider,
    required this.languageProvider,
    required this.activityProvider,
  });

  final Scheme scheme;
  final BookmarkProvider bookmarkProvider;
  final ChecklistProvider checklistProvider;
  final LanguageProvider languageProvider;
  final ActivityProvider activityProvider;

  @override
  State<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends State<SchemeDetailScreen> {
  @override
  void initState() {
    super.initState();
    widget.activityProvider.recordSchemeView(widget.scheme);
  }

  void _openNoteSheet(BuildContext context) {
    final existing = widget.bookmarkProvider.entryFor(widget.scheme.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => BookmarkNoteSheet(
        schemeTitle: widget.scheme.title,
        initialStatus: existing?.status ?? BookmarkStatus.shortlisted,
        initialNote: existing?.personalNote ?? '',
        onSave: (status, note) async {
          await widget.bookmarkProvider.updateStatus(widget.scheme.id, status);
          await widget.bookmarkProvider.updateNote(widget.scheme.id, note);
        },
      ),
    );
  }

  Future<void> _copySummary(BuildContext context) async {
    final summary = ExportService.formatSchemeReadinessSummary(
      scheme: widget.scheme,
      bookmark: widget.bookmarkProvider.entryFor(widget.scheme.id),
      completedStepIds: widget.checklistProvider.completedStepIds,
    );
    await Clipboard.setData(ClipboardData(text: summary));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Scheme guide & checklist copied.')),
    );
  }

  Future<void> _launchOfficialUrl(BuildContext context) async {
    final uri = Uri.tryParse(widget.scheme.officialUrl);
    var launched = false;
    if (uri != null) {
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        launched = false;
      }
    }
    if (!launched && context.mounted) {
      await Clipboard.setData(ClipboardData(text: widget.scheme.officialUrl));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Official link copied: ${widget.scheme.officialUrl}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 4,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.bookmarkProvider,
          widget.checklistProvider,
          widget.languageProvider,
        ]),
        builder: (context, _) {
          final isTamil = widget.languageProvider.isTamil;
          final strings = widget.languageProvider.strings;
          final bookmark = widget.bookmarkProvider.entryFor(widget.scheme.id);
          final isBookmarked = bookmark != null;

          return Scaffold(
            appBar: AppBar(
              title: Text(widget.scheme.shortName),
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
                  onPressed: () async {
                    final added = await widget.bookmarkProvider
                        .toggleBookmark(widget.scheme.id);
                    if (added) {
                      await widget.activityProvider.logEvent(
                        actionType: ActivityActionType.bookmarked,
                        title: widget.scheme.title,
                        schemeId: widget.scheme.id,
                      );
                    }
                  },
                  icon: Icon(
                    isBookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_border_outlined,
                    color: isBookmarked ? theme.colorScheme.primary : null,
                  ),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: strings.tabOverview),
                  Tab(text: strings.tabRequirements),
                  Tab(text: strings.tabExamples),
                  Tab(text: strings.tabNextSteps),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _OverviewTab(
                  scheme: widget.scheme,
                  isTamil: isTamil,
                  strings: strings,
                  status: bookmark?.status,
                  personalNote: bookmark?.personalNote,
                  onEditNote: () => _openNoteSheet(context),
                  onOpenPortal: () => _launchOfficialUrl(context),
                ),
                _RequirementsTab(scheme: widget.scheme, strings: strings),
                _ExamplesTab(scheme: widget.scheme),
                _NextStepsTab(
                  scheme: widget.scheme,
                  completedStepIds: widget.checklistProvider.completedStepIds,
                  onToggleStep: (stepId) {
                    widget.checklistProvider.toggleStep(stepId);
                    widget.activityProvider.logEvent(
                      actionType: ActivityActionType.checklist,
                      title: '${widget.scheme.shortName}: step completed',
                      schemeId: widget.scheme.id,
                    );
                  },
                  onResetSteps: () =>
                      widget.checklistProvider.resetSchemeSteps(widget.scheme),
                  onOpenPortal: () => _launchOfficialUrl(context),
                  strings: strings,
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
    required this.isTamil,
    required this.strings,
    required this.status,
    required this.personalNote,
    required this.onEditNote,
    required this.onOpenPortal,
  });

  final Scheme scheme;
  final bool isTamil;
  final AppStrings strings;
  final BookmarkStatus? status;
  final String? personalNote;
  final VoidCallback onEditNote;
  final VoidCallback onOpenPortal;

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
              label: Text(scheme.category.localizedLabel(isTamil)),
            ),
            Chip(label: Text(scheme.applicationChannel.localizedLabel(isTamil))),
            Chip(
              avatar: const Icon(Icons.verified_outlined, size: 16),
              label: Text('${strings.verifiedOn}: ${scheme.verifiedDate}'),
            ),
            if (status != null)
              Chip(
                avatar: Icon(status!.icon, size: 16, color: status!.color),
                label: Text(status!.label),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          scheme.localizedTitle(isTamil),
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          scheme.localizedMinistry(isTamil),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        InfoCalloutBanner(
          icon: Icons.verified_outlined,
          title: strings.benefitsLabel,
          body:
              '${scheme.benefit.localizedHeadline(isTamil)}\n${scheme.benefit.disbursementMode}',
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          isTamil ? 'திட்ட விவரம்' : 'About This Scheme',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          scheme.localizedSummary(isTamil),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(
                  label: strings.officialPortalLabel,
                  value: '${scheme.officialPortalLabel}\n${scheme.officialUrl}',
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.tonalIcon(
                  onPressed: onOpenPortal,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(strings.openPortal),
                ),
                const Divider(height: AppSpacing.lg),
                _DetailRow(
                  label: isTamil ? 'செயலாக்க காலம்' : 'Processing Window',
                  value: scheme.processingWindow,
                ),
                const Divider(height: AppSpacing.lg),
                _DetailRow(
                  label: isTamil ? 'காலக்கெடு குறிப்பு' : 'Timeline Note',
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
            title: Text(isTamil ? 'தனிப்பட்ட குறிப்பு' : 'Personal Bookmark Note'),
            subtitle: Text(
              (personalNote != null && personalNote!.trim().isNotEmpty)
                  ? personalNote!
                  : (isTamil
                      ? 'உங்கள் நினைவூட்டலைச் சேர்க்க தட்டவும்.'
                      : 'Tap to add your own reminder, office visit date, or document status.'),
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
  const _RequirementsTab({required this.scheme, required this.strings});

  final Scheme scheme;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text(strings.eligibilityLabel, style: theme.textTheme.titleLarge),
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
        Text(strings.documentsLabel, style: theme.textTheme.titleLarge),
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
    required this.onOpenPortal,
    required this.strings,
  });

  final Scheme scheme;
  final Set<String> completedStepIds;
  final ValueChanged<String> onToggleStep;
  final VoidCallback onResetSteps;
  final VoidCallback onOpenPortal;
  final AppStrings strings;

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
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: onOpenPortal,
          icon: const Icon(Icons.open_in_new),
          label: Text('${strings.openPortal} (${scheme.officialPortalLabel})'),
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
