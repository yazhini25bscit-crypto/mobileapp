/// Structured eligibility requirement for a government scheme.
class EligibilityRule {
  const EligibilityRule({
    required this.label,
    required this.requirement,
    this.isMandatory = true,
  });

  final String label;
  final String requirement;
  final bool isMandatory;

  Map<String, dynamic> toJson() => {
        'label': label,
        'requirement': requirement,
        'isMandatory': isMandatory,
      };

  factory EligibilityRule.fromJson(Map<String, dynamic> json) => EligibilityRule(
        label: json['label'] as String,
        requirement: json['requirement'] as String,
        isMandatory: (json['isMandatory'] as bool?) ?? true,
      );
}
