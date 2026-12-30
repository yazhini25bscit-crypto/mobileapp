/// Real-world citizen scenario illustrating how a scheme works in practice.
class SchemeExample {
  const SchemeExample({
    required this.id,
    required this.personaTitle,
    required this.locationType,
    required this.scenario,
    required this.benefitReceived,
    required this.outcome,
  });

  final String id;
  final String personaTitle;
  final String locationType;
  final String scenario;
  final String benefitReceived;
  final String outcome;

  Map<String, dynamic> toJson() => {
        'id': id,
        'personaTitle': personaTitle,
        'locationType': locationType,
        'scenario': scenario,
        'benefitReceived': benefitReceived,
        'outcome': outcome,
      };

  factory SchemeExample.fromJson(Map<String, dynamic> json) => SchemeExample(
        id: json['id'] as String,
        personaTitle: json['personaTitle'] as String,
        locationType: json['locationType'] as String,
        scenario: json['scenario'] as String,
        benefitReceived: json['benefitReceived'] as String,
        outcome: json['outcome'] as String,
      );
}
