import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../data/scheme_repository.dart';
import '../models/activity_log.dart';
import '../models/scheme.dart';
import '../providers/activity_provider.dart';
import '../providers/language_provider.dart';

/// Side-by-side comparison of two government schemes across key dimensions.
class SchemeComparisonScreen extends StatefulWidget {
  const SchemeComparisonScreen({
    super.key,
    required this.languageProvider,
    required this.activityProvider,
    this.initialLeftId,
    this.initialRightId,
  });

  final LanguageProvider languageProvider;
  final ActivityProvider activityProvider;
  final String? initialLeftId;
  final String? initialRightId;

  @override
  State<SchemeComparisonScreen> createState() => _SchemeComparisonScreenState();
}

class _SchemeComparisonScreenState extends State<SchemeComparisonScreen> {
  late Scheme _leftScheme;
  late Scheme _rightScheme;

  @override
  void initState() {
    super.initState();
    final all = SchemeRepository.allSchemes;
    _leftScheme = (widget.initialLeftId != null
            ? SchemeRepository.findById(widget.initialLeftId!)
            : null) ??
        all.first;
    _rightScheme = (widget.initialRightId != null
            ? SchemeRepository.findById(widget.initialRightId!)
            : null) ??
        all[1];
    widget.activityProvider.logEvent(
      actionType: ActivityActionType.compared,
      title: '${_leftScheme.shortName} vs ${_rightScheme.shortName}',
      schemeId: _leftScheme.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = SchemeRepository.allSchemes;

    return ListenableBuilder(
      listenable: widget.languageProvider,
      builder: (context, _) {
        final isTamil = widget.languageProvider.isTamil;
        final strings = widget.languageProvider.strings;

        return Scaffold(
          appBar: AppBar(title: Text(strings.compareSchemes)),
          body: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<Scheme>(
                      initialValue: _leftScheme,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'திட்டம் 1' : 'Scheme A',
                      ),
                      items: [
                        for (final s in all)
                          DropdownMenuItem(
                            value: s,
                            child: Text(
                              s.shortName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (s) {
                        if (s != null) setState(() => _leftScheme = s);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: DropdownButtonFormField<Scheme>(
                      initialValue: _rightScheme,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'திட்டம் 2' : 'Scheme B',
                      ),
                      items: [
                        for (final s in all)
                          DropdownMenuItem(
                            value: s,
                            child: Text(
                              s.shortName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (s) {
                        if (s != null) setState(() => _rightScheme = s);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _CompareRow(
                label: strings.benefitsLabel,
                left: _leftScheme.benefit.localizedHeadline(isTamil),
                right: _rightScheme.benefit.localizedHeadline(isTamil),
                theme: theme,
              ),
              _CompareRow(
                label: isTamil ? 'துறை' : 'Department',
                left: _leftScheme.localizedMinistry(isTamil),
                right: _rightScheme.localizedMinistry(isTamil),
                theme: theme,
              ),
              _CompareRow(
                label: strings.eligibilityLabel,
                left: _leftScheme.eligibilityRules
                    .map((e) => '• ${e.label}: ${e.requirement}')
                    .join('\n'),
                right: _rightScheme.eligibilityRules
                    .map((e) => '• ${e.label}: ${e.requirement}')
                    .join('\n'),
                theme: theme,
              ),
              _CompareRow(
                label: strings.documentsLabel,
                left: _leftScheme.requiredDocuments
                    .map((d) => '• $d')
                    .join('\n'),
                right: _rightScheme.requiredDocuments
                    .map((d) => '• $d')
                    .join('\n'),
                theme: theme,
              ),
              _CompareRow(
                label: isTamil ? 'விண்ணப்ப முறை' : 'Application Process',
                left:
                    '${_leftScheme.applicationChannel.localizedLabel(isTamil)}\n${_leftScheme.nextSteps.length} steps • ${_leftScheme.processingWindow}',
                right:
                    '${_rightScheme.applicationChannel.localizedLabel(isTamil)}\n${_rightScheme.nextSteps.length} steps • ${_rightScheme.processingWindow}',
                theme: theme,
              ),
              _CompareRow(
                label: strings.verifiedOn,
                left: _leftScheme.verifiedDate,
                right: _rightScheme.verifiedDate,
                theme: theme,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({
    required this.label,
    required this.left,
    required this.right,
    required this.theme,
  });

  final String label;
  final String left;
  final String right;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(left, style: theme.textTheme.bodySmall)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(right, style: theme.textTheme.bodySmall)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
