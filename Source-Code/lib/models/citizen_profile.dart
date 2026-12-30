import 'scheme.dart';

/// Life-stage role options used in the quick eligibility matching activity.
enum CitizenRole {
  student('Student / Youth'),
  farmer('Farmer / Rural Worker'),
  womanEntrepreneur('Woman / Caregiver'),
  smallBusiness('Artisan / Small Business'),
  seniorCitizen('Senior Citizen (60+)'),
  homeSeeker('Family / Home Seeker');

  const CitizenRole(this.label);
  final String label;
}

/// Income bracket tiers for quick scheme relevance matching.
enum IncomeTier {
  ews('Up to ₹3 Lakh / year'),
  middle('₹3 Lakh – ₹8 Lakh / year'),
  general('Any / Non-income linked');

  const IncomeTier(this.label);
  final String label;
}

/// Residential setting for eligibility guidance.
enum ResidenceArea {
  rural('Rural / Village'),
  urban('Urban / Town'),
  both('Both Rural & Urban');

  const ResidenceArea(this.label);
  final String label;
}

/// Profile input for the Savevia guided eligibility activity.
class CitizenProfile {
  const CitizenProfile({
    required this.role,
    required this.incomeTier,
    required this.residenceArea,
    this.needsFinancialSupport = true,
    this.needsSkillOrHealth = false,
  });

  final CitizenRole role;
  final IncomeTier incomeTier;
  final ResidenceArea residenceArea;
  final bool needsFinancialSupport;
  final bool needsSkillOrHealth;
}

/// Scored scheme recommendation produced by the eligibility matcher.
class EligibilityMatchResult {
  const EligibilityMatchResult({
    required this.scheme,
    required this.score,
    required this.matchReasons,
  });

  final Scheme scheme;
  final int score;
  final List<String> matchReasons;
}
