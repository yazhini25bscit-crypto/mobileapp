import 'package:material_ui/material_ui.dart';

import '../core/constants/bookmark_status.dart';
import '../core/theme/app_spacing.dart';

/// Bottom sheet allowing citizens to update bookmark status and personal notes.
class BookmarkNoteSheet extends StatefulWidget {
  const BookmarkNoteSheet({
    super.key,
    required this.schemeTitle,
    required this.initialStatus,
    required this.initialNote,
    required this.onSave,
  });

  final String schemeTitle;
  final BookmarkStatus initialStatus;
  final String initialNote;
  final void Function(BookmarkStatus status, String note) onSave;

  @override
  State<BookmarkNoteSheet> createState() => _BookmarkNoteSheetState();
}

class _BookmarkNoteSheetState extends State<BookmarkNoteSheet> {
  late BookmarkStatus _status;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Organize Bookmark', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(widget.schemeTitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Text('Application Status', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final status in BookmarkStatus.values)
                ChoiceChip(
                  avatar: Icon(status.icon, size: 16, color: status.color),
                  label: Text(status.label),
                  selected: _status == status,
                  onSelected: (_) => setState(() => _status = status),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Personal Note / Reminder',
              hintText:
                  'e.g., Visit ward office Tuesday for income certificate renewal',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onSave(_status, _controller.text);
                Navigator.of(context).pop();
              },
              child: const Text('Save Bookmark Details'),
            ),
          ),
        ],
      ),
    );
  }
}
