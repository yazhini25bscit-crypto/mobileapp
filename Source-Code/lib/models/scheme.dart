import '../core/constants/scheme_categories.dart';
import 'checklist_item.dart';
import 'eligibility_rule.dart';
import 'scheme_example.dart';

/// How a citizen submits or accesses a government scheme.
enum ApplicationChannel {
  online('Online Portal', 'ஆன்லைன் தளம்'),
  offline('Local Civic Office', 'நேரடி அரசு அலுவலகம்'),
  hybrid('Online or Service Center', 'ஆன்லைன் / இ-சேவை மையம்');

  const ApplicationChannel(this.label, this.labelTa);
  final String label;
  final String labelTa;

  String localizedLabel(bool isTamil) => isTamil ? labelTa : label;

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
    this.headlineTa,
  });

  final String headline;
  final String benefitType;
  final String disbursementMode;
  final String? headlineTa;

  String localizedHeadline(bool isTamil) =>
      (isTamil && headlineTa != null) ? headlineTa! : headline;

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
    this.officialUrl = 'https://www.myscheme.gov.in/',
    this.verifiedDate = '15 Dec 2026',
    this.titleTa,
    this.ministryTa,
    this.summaryTa,
    this.minAge = 0,
    this.maxAge = 100,
    this.maxIncomeLakhs,
    this.eligibleStates = const ['All India'],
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
  final String officialUrl;
  final String verifiedDate;
  final String? titleTa;
  final String? ministryTa;
  final String? summaryTa;
  final int minAge;
  final int maxAge;
  final double? maxIncomeLakhs;
  final List<String> eligibleStates;
  final bool isFeatured;
  final List<String> tags;
  final List<String> commonPitfalls;

  String localizedTitle(bool isTamil) =>
      (isTamil && titleTa != null) ? titleTa! : title;

  String localizedMinistry(bool isTamil) =>
      (isTamil && ministryTa != null) ? ministryTa! : ministry;

  String localizedSummary(bool isTamil) =>
      (isTamil && summaryTa != null) ? summaryTa! : summary;

  /// Combined text corpus used for bilingual search across scheme details.
  String get searchableText => [
        title,
        titleTa ?? '',
        shortName,
        ministry,
        ministryTa ?? '',
        category.label,
        category.labelTa,
        summary,
        summaryTa ?? '',
        benefit.headline,
        benefit.headlineTa ?? '',
        benefit.benefitType,
        officialPortalLabel,
        ...targetGroups,
        ...requiredDocuments,
        ...tags,
        ...eligibilityRules.map((e) => '${e.label} ${e.requirement}'),
        ...examples.map((ex) => '${ex.personaTitle} ${ex.scenario} ${ex.outcome}'),
      ].join(' ');
}
