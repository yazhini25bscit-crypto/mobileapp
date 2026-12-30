/// Represents an actionable step in a scheme's next-step application guide.
class ChecklistStep {
  const ChecklistStep({
    required this.id,
    required this.stepNumber,
    required this.title,
    required this.description,
    this.estimatedTime = '15 mins',
    this.tip,
  });

  final String id;
  final int stepNumber;
  final String title;
  final String description;
  final String estimatedTime;
  final String? tip;

  Map<String, dynamic> toJson() => {
        'id': id,
        'stepNumber': stepNumber,
        'title': title,
        'description': description,
        'estimatedTime': estimatedTime,
        'tip': tip,
      };

  factory ChecklistStep.fromJson(Map<String, dynamic> json) => ChecklistStep(
        id: json['id'] as String,
        stepNumber: json['stepNumber'] as int,
        title: json['title'] as String,
        description: json['description'] as String,
        estimatedTime: (json['estimatedTime'] as String?) ?? '15 mins',
        tip: json['tip'] as String?,
      );
}

/// A universal or scheme-linked readiness checklist item tracked by the citizen.
class ReadinessChecklistItem {
  const ReadinessChecklistItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryLabel,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryLabel;
  final bool isCompleted;

  ReadinessChecklistItem copyWith({bool? isCompleted}) {
    return ReadinessChecklistItem(
      id: id,
      title: title,
      subtitle: subtitle,
      categoryLabel: categoryLabel,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
