import '../core/constants/scheme_categories.dart';
import '../models/citizen_profile.dart';
import '../models/scheme.dart';

/// Matches a citizen's profile against government schemes with clear explanations.
abstract final class EligibilityService {
  static List<EligibilityMatchResult> matchSchemes(
    List<Scheme> catalog,
    CitizenProfile profile,
  ) {
    final results = <EligibilityMatchResult>[];

    for (final scheme in catalog) {
      var score = 0;
      final reasons = <String>[];

      // Match citizen role against scheme target groups and category
      switch (profile.role) {
        case CitizenRole.student:
          if (scheme.category == SchemeCategory.education ||
              scheme.category == SchemeCategory.employment ||
              scheme.targetGroups.contains('Student')) {
            score += 45;
            reasons.add('Designed for students and youth skill progression.');
          }
        case CitizenRole.farmer:
          if (scheme.category == SchemeCategory.agriculture ||
              scheme.targetGroups.contains('Farmer')) {
            score += 45;
            reasons.add('Directly supports farming households and crop cycles.');
          }
        case CitizenRole.womanEntrepreneur:
          if (scheme.category == SchemeCategory.womenChild ||
              scheme.targetGroups.contains('Woman') ||
              scheme.targetGroups.contains('Caregiver')) {
            score += 45;
            reasons.add('Prioritizes women applicants, mothers, or girl-child savings.');
          }
        case CitizenRole.smallBusiness:
          if (scheme.category == SchemeCategory.enterprise ||
              scheme.targetGroups.contains('Artisan') ||
              scheme.targetGroups.contains('Small Business')) {
            score += 45;
            reasons.add('Provides credit, toolkits, or enterprise capital without collateral.');
          }
        case CitizenRole.seniorCitizen:
          if (scheme.category == SchemeCategory.seniors ||
              scheme.targetGroups.contains('Senior Citizen')) {
            score += 45;
            reasons.add('Built for citizens aged 60+ seeking pension or health security.');
          }
        case CitizenRole.homeSeeker:
          if (scheme.category == SchemeCategory.housing ||
              scheme.targetGroups.contains('Home Seeker') ||
              scheme.targetGroups.contains('Family')) {
            score += 45;
            reasons.add('Helps families access housing subsidies or household protection.');
          }
      }

      // Match residential setting
      if (profile.residenceArea == ResidenceArea.rural &&
          scheme.targetGroups.contains('Rural')) {
        score += 15;
        reasons.add('Covers rural blocks and Gram Panchayat applicants.');
      } else if (profile.residenceArea == ResidenceArea.urban &&
          scheme.targetGroups.contains('Urban')) {
        score += 15;
        reasons.add('Available across municipal and urban service centers.');
      } else if (profile.residenceArea == ResidenceArea.both) {
        score += 10;
      }

      // Match income tier alignment
      if (profile.incomeTier == IncomeTier.ews) {
        if (scheme.category == SchemeCategory.healthcare ||
            scheme.category == SchemeCategory.housing ||
            scheme.category == SchemeCategory.education) {
          score += 20;
          reasons.add('Strong fit for lower-income and EWS households.');
        } else {
          score += 10;
        }
      } else if (profile.incomeTier == IncomeTier.middle) {
        if (scheme.category == SchemeCategory.enterprise ||
            scheme.category == SchemeCategory.womenChild ||
            scheme.category == SchemeCategory.seniors) {
          score += 15;
          reasons.add('Accessible for middle-income and self-employed families.');
        }
      } else {
        score += 10;
        if (scheme.category == SchemeCategory.seniors ||
            scheme.category == SchemeCategory.womenChild ||
            scheme.category == SchemeCategory.enterprise) {
          score += 10;
          reasons.add('No strict BPL income ceiling required.');
        }
      }

      // Optional priority toggles
      if (profile.needsSkillOrHealth &&
          (scheme.category == SchemeCategory.healthcare ||
              scheme.category == SchemeCategory.employment)) {
        score += 15;
        reasons.add('Matches your focus on healthcare cover or skill income.');
      }

      if (profile.needsFinancialSupport &&
          scheme.benefit.disbursementMode.toLowerCase().contains('dbt')) {
        score += 10;
        reasons.add('Delivers direct financial benefit via DBT.');
      }

      if (score >= 30 && reasons.isNotEmpty) {
        results.add(
          EligibilityMatchResult(
            scheme: scheme,
            score: score.clamp(0, 100),
            matchReasons: reasons,
          ),
        );
      }
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }
}
