/// Formatting helpers for percentages, dates, and benefit labels.
abstract final class Formatters {
  static String completionPercentage(int completed, int total) {
    if (total <= 0) return '0%';
    final percent = ((completed / total) * 100).round().clamp(0, 100);
    return '$percent%';
  }

  static double completionRatio(int completed, int total) {
    if (total <= 0) return 0;
    return (completed / total).clamp(0.0, 1.0);
  }

  static String shortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[date.month - 1];
    return '${date.day.toString().padLeft(2, '0')} $month ${date.year}';
  }

  static String pluralize(int count, String singular, [String? plural]) {
    if (count == 1) return '$count $singular';
    return '$count ${plural ?? '${singular}s'}';
  }
}
