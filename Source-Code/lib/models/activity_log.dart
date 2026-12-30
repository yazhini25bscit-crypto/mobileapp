/// Type of citizen engagement event logged in Activity Tracker.
enum ActivityActionType {
  viewed('Viewed Scheme', 'திட்டம் பார்க்கப்பட்டது'),
  bookmarked('Bookmarked Scheme', 'திட்டம் சேமிக்கப்பட்டது'),
  checklist('Completed Checklist Step', 'படி முடிக்கப்பட்டது'),
  eligibility('Checked Eligibility', 'தகுதி சரிபார்க்கப்பட்டது'),
  compared('Compared Schemes', 'திட்டங்கள் ஒப்பிடப்பட்டது');

  const ActivityActionType(this.label, this.labelTa);
  final String label;
  final String labelTa;

  static ActivityActionType fromName(String value) {
    return ActivityActionType.values.firstWhere(
      (a) => a.name == value,
      orElse: () => ActivityActionType.viewed,
    );
  }
}

/// Chronological activity entry for Savevia's Activity Tracker.
class ActivityLogEntry {
  const ActivityLogEntry({
    required this.id,
    required this.actionType,
    required this.title,
    required this.createdAt,
    this.schemeId,
  });

  final String id;
  final ActivityActionType actionType;
  final String title;
  final DateTime createdAt;
  final String? schemeId;

  Map<String, dynamic> toMap() => {
        'id': id,
        'action_type': actionType.name,
        'scheme_id': schemeId,
        'title': title,
        'created_at': createdAt.toIso8601String(),
      };

  factory ActivityLogEntry.fromMap(Map<String, dynamic> map) =>
      ActivityLogEntry(
        id: map['id'] as String,
        actionType: ActivityActionType.fromName(
          (map['action_type'] as String?) ?? 'viewed',
        ),
        schemeId: map['scheme_id'] as String?,
        title: map['title'] as String,
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
            DateTime(2026, 1, 1),
      );
}
