import '../core/constants/scheme_categories.dart';
import 'checklist_item.dart';
import 'eligibility_rule.dart';
import 'scheme_example.dart';

/// How a citizen submits or accesses a government scheme.
enum ApplicationChannel {
  online('Online Portal'),
  offline('Local Civic Office'),
  hybrid('Online or Service Center');

  const ApplicationChannel(this.label);
  final String label;

  static ApplicationChannel fromName(String name) {
    return ApplicationChannel.values.firstWhere(
      (c) => c.name == name,
      orElse: () => ApplicationChannel.hybrid,
    );
  }
}

/// Concise headline benefit offered by a scheme.
class BenefitSummary {
  const BenefitSummary({
    required this.headline,
    required this.benefitType,
    required this.disbursementMode,
  });

  final String headline;
  final String benefitType;
  final String disbursementMode;

  Map<String, dynamic> toJson() => {
        'headline': headline,
        'benefitType': benefitType,
        'disbursementMode': disbursementMode,
      };

  factory BenefitSummary.fromJson(Map<String, dynamic> json) => BenefitSummary(
        headline: json['headline'] as String,
        benefitType: json['benefitType'] as String,
        disbursementMode: json['disbursementMode'] as String,
      );
}

/// Full structured representation of a government service or welfare scheme.
class Scheme {
  const Scheme({
    required this.id,
    required this.title,
    required this.shortName,
    required this.ministry,
    required this.category,
    required this.summary,
    required this.benefit,
    required this.targetGroups,
    required this.eligibilityRules,
    required this.requiredDocuments,
    required this.examples,
    required this.nextSteps,
    required this.applicationChannel,
    required this.officialPortalLabel,
    required this.processingWindow,
    required this.deadlineNote,
    this.isFeatured = false,
    this.tags = const [],
    this.commonPitfalls = const [],
  });

  final String id;
  final String title;
  final String shortName;
  final String ministry;
  final SchemeCategory category;
  final String summary;
  final BenefitSummary benefit;
  final List<String> targetGroups;
  final List<EligibilityRule> eligibilityRules;
  final List<String> requiredDocuments;
  final List<SchemeExample> examples;
  final List<ChecklistStep> nextSteps;
  final ApplicationChannel applicationChannel;
  final String officialPortalLabel;
  final String processingWindow;
  final String deadlineNote;
  final bool isFeatured;
  final List<String> tags;
  final List<String> commonPitfalls;

  /// Combined text corpus used for full-text search across scheme details.
  String get searchableText => [
        title,
        shortName,
        ministry,
        category.label,
        summary,
        benefit.headline,
        benefit.benefitType,
        ...targetGroups,
        ...requiredDocuments,
        ...tags,
        ...eligibilityRules.map((e) => '${e.label} ${e.requirement}'),
        ...examples.map((ex) => '${ex.personaTitle} ${ex.scenario} ${ex.outcome}'),
      ].join(' ');
}
