import '../core/constants/scheme_categories.dart';
import '../models/citizen_profile.dart';
import '../models/scheme.dart';

/// Matches a citizen's age, income, occupation, and state against government schemes.
abstract final class EligibilityService {
  static List<EligibilityMatchResult> matchSchemes(
    List<Scheme> catalog,
    CitizenProfile profile,
  ) {
    final results = <EligibilityMatchResult>[];

    for (final scheme in catalog) {
      var score = 0;
      final reasons = <String>[];

      // 1. Age window check
      if (profile.age < scheme.minAge || profile.age > scheme.maxAge) {
        continue;
      }
      if (scheme.minAge > 0 || scheme.maxAge < 100) {
        score += 10;
        reasons.add(
          'Fits age criteria (${scheme.minAge}–${scheme.maxAge} yrs).',
        );
      }

      // 2. State applicability check
      final stateMatches = scheme.eligibleStates.contains('All India') ||
          scheme.eligibleStates.any(
            (s) => s.toLowerCase() == profile.state.toLowerCase(),
          );
      if (!stateMatches) continue;
      if (!scheme.eligibleStates.contains('All India')) {
        score += 15;
        reasons.add('Specifically available in ${profile.state}.');
      }

      // 3. Occupation / role alignment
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

      // 4. Income check
      final income = profile.effectiveIncomeLakhs;
      if (scheme.maxIncomeLakhs != null) {
        if (income <= scheme.maxIncomeLakhs!) {
          score += 20;
          reasons.add(
            'Annual income within scheme limit (≤ ₹${scheme.maxIncomeLakhs!.toStringAsFixed(1)}L).',
          );
        } else {
          // Slightly reduce score if over explicit ceiling
          score -= 20;
        }
      } else if (profile.incomeTier == IncomeTier.general ||
          profile.incomeTier == IncomeTier.middle) {
        score += 10;
        reasons.add('No strict BPL income ceiling required.');
      }

      // 5. Residential area
      if (profile.residenceArea == ResidenceArea.rural &&
          scheme.targetGroups.contains('Rural')) {
        score += 10;
        reasons.add('Covers rural blocks and Gram Panchayat applicants.');
      } else if (profile.residenceArea == ResidenceArea.urban &&
          scheme.targetGroups.contains('Urban')) {
        score += 10;
        reasons.add('Available across municipal and urban service centers.');
      } else if (profile.residenceArea == ResidenceArea.both) {
        score += 8;
      }

      // 6. Optional priority toggles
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
