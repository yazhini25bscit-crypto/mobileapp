/// Category of local citizen notification.
enum NotificationType {
  reminder('Reminder', 'நினைவூட்டல்'),
  schemeUpdate('Scheme Update', 'திட்ட புதுப்பிப்பு'),
  pendingDocs('Pending Documents', 'நிலுவை ஆவணங்கள்'),
  deadline('Deadline Alert', 'கடைசி தேதி');

  const NotificationType(this.label, this.labelTa);
  final String label;
  final String labelTa;

  static NotificationType fromName(String value) {
    return NotificationType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => NotificationType.reminder,
    );
  }
}

/// Notification history entry stored in SQLite and displayed in Savevia.
class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.titleTa,
    required this.body,
    required this.bodyTa,
    required this.type,
    required this.createdAt,
    this.schemeId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String titleTa;
  final String body;
  final String bodyTa;
  final NotificationType type;
  final DateTime createdAt;
  final String? schemeId;
  final bool isRead;

  AppNotificationItem copyWith({bool? isRead}) => AppNotificationItem(
        id: id,
        title: title,
        titleTa: titleTa,
        body: body,
        bodyTa: bodyTa,
        type: type,
        createdAt: createdAt,
        schemeId: schemeId,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'title_ta': titleTa,
        'body': body,
        'body_ta': bodyTa,
        'type': type.name,
        'scheme_id': schemeId,
        'created_at': createdAt.toIso8601String(),
        'is_read': isRead ? 1 : 0,
      };

  factory AppNotificationItem.fromMap(Map<String, dynamic> map) =>
      AppNotificationItem(
        id: map['id'] as String,
        title: map['title'] as String,
        titleTa: (map['title_ta'] as String?) ?? map['title'] as String,
        body: map['body'] as String,
        bodyTa: (map['body_ta'] as String?) ?? map['body'] as String,
        type: NotificationType.fromName((map['type'] as String?) ?? 'reminder'),
        schemeId: map['scheme_id'] as String?,
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
            DateTime(2026, 1, 1),
        isRead: (map['is_read'] as int? ?? 0) == 1,
      );
}
