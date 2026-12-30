import '../core/constants/bookmark_status.dart';

/// Persisted user bookmark for a government scheme with status and notes.
class BookmarkEntry {
  const BookmarkEntry({
    required this.schemeId,
    required this.status,
    required this.savedAt,
    this.personalNote = '',
    this.isPinned = false,
  });

  final String schemeId;
  final BookmarkStatus status;
  final DateTime savedAt;
  final String personalNote;
  final bool isPinned;

  BookmarkEntry copyWith({
    BookmarkStatus? status,
    DateTime? savedAt,
    String? personalNote,
    bool? isPinned,
  }) {
    return BookmarkEntry(
      schemeId: schemeId,
      status: status ?? this.status,
      savedAt: savedAt ?? this.savedAt,
      personalNote: personalNote ?? this.personalNote,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemeId': schemeId,
        'status': status.id,
        'savedAt': savedAt.toIso8601String(),
        'personalNote': personalNote,
        'isPinned': isPinned,
      };

  factory BookmarkEntry.fromJson(Map<String, dynamic> json) => BookmarkEntry(
        schemeId: json['schemeId'] as String,
        status: BookmarkStatus.fromId(json['status'] as String? ?? 'shortlisted'),
        savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ??
            DateTime(2026, 1, 1),
        personalNote: (json['personalNote'] as String?) ?? '',
        isPinned: (json['isPinned'] as bool?) ?? false,
      );
}
