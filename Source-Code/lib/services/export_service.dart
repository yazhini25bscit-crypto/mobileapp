import '../core/utils/formatters.dart';
import '../models/bookmark_entry.dart';
import '../models/scheme.dart';

/// Formats bookmarked scheme details and checklist progress into shareable plain text.
abstract final class ExportService {
  static String formatSchemeReadinessSummary({
    required Scheme scheme,
    BookmarkEntry? bookmark,
    required Set<String> completedStepIds,
  }) {
    final totalSteps = scheme.nextSteps.length;
    final doneSteps =
        scheme.nextSteps.where((s) => completedStepIds.contains(s.id)).length;
    final buffer = StringBuffer()
      ..writeln('SAVEVIA SCHEME SUMMARY')
      ..writeln('======================')
      ..writeln('Scheme: ${scheme.title}')
      ..writeln('Ministry: ${scheme.ministry}')
      ..writeln('Benefit: ${scheme.benefit.headline}')
      ..writeln('Portal: ${scheme.officialPortalLabel}');

    if (bookmark != null) {
      buffer
        ..writeln('Bookmark Status: ${bookmark.status.label}')
        ..writeln('Saved On: ${Formatters.shortDate(bookmark.savedAt)}');
      if (bookmark.personalNote.trim().isNotEmpty) {
        buffer.writeln('Personal Note: ${bookmark.personalNote.trim()}');
      }
    }

    buffer
      ..writeln('')
      ..writeln('Required Documents:');
    for (final doc in scheme.requiredDocuments) {
      buffer.writeln('- $doc');
    }

    buffer
      ..writeln('')
      ..writeln(
        'Next-Step Checklist ($doneSteps/$totalSteps — ${Formatters.completionPercentage(doneSteps, totalSteps)}):',
      );
    for (final step in scheme.nextSteps) {
      final mark = completedStepIds.contains(step.id) ? '[x]' : '[ ]';
      buffer.writeln('$mark ${step.stepNumber}. ${step.title}');
    }

    return buffer.toString().trimRight();
  }

  static String formatBookmarksDigest({
    required List<({Scheme scheme, BookmarkEntry entry})> items,
    required Set<String> completedStepIds,
  }) {
    if (items.isEmpty) {
      return 'No schemes bookmarked yet in Savevia.';
    }
    final buffer = StringBuffer()
      ..writeln('MY SAVEVIA BOOKMARKED SCHEMES (${items.length})')
      ..writeln('=======================================');

    for (final item in items) {
      final total = item.scheme.nextSteps.length;
      final done = item.scheme.nextSteps
          .where((s) => completedStepIds.contains(s.id))
          .length;
      buffer
        ..writeln('')
        ..writeln('* ${item.scheme.title} [${item.entry.status.label}]')
        ..writeln('  Benefit: ${item.scheme.benefit.headline}')
        ..writeln('  Checklist: $done/$total steps done')
        ..writeln('  Portal: ${item.scheme.officialPortalLabel}');
      if (item.entry.personalNote.trim().isNotEmpty) {
        buffer.writeln('  Note: ${item.entry.personalNote.trim()}');
      }
    }
    return buffer.toString().trimRight();
  }
}
