import 'scheme.dart';

/// Life-stage occupation options used in the Eligibility Checker.
enum CitizenRole {
  student('Student / Youth', 'மாணவர் / இளைஞர்'),
  farmer('Farmer / Rural Worker', 'விவசாயி'),
  womanEntrepreneur('Woman / Caregiver', 'பெண் / தாய்'),
  smallBusiness('Artisan / Small Business', 'கைவினைஞர் / சிறு தொழில்'),
  seniorCitizen('Senior Citizen (60+)', 'மூத்த குடிமக்கள் (60+)'),
  homeSeeker('Family / Home Seeker', 'குடும்பம் / வீடு தேடுபவர்');

  const CitizenRole(this.label, this.labelTa);
  final String label;
  final String labelTa;

  String localizedLabel(bool isTamil) => isTamil ? labelTa : label;
}

/// Income bracket tiers for quick scheme relevance matching.
enum IncomeTier {
  ews('Up to ₹3 Lakh / year', 'ஆண்டு வருமானம் ₹3 லட்சம் வரை', 3.0),
  middle('₹3 Lakh – ₹8 Lakh / year', '₹3 – ₹8 லட்சம் / ஆண்டு', 8.0),
  general('Any / Non-income linked', 'வருமான வரம்பு இல்லை', 25.0);

  const IncomeTier(this.label, this.labelTa, this.upperLakhs);
  final String label;
  final String labelTa;
  final double upperLakhs;

  String localizedLabel(bool isTamil) => isTamil ? labelTa : label;
}

/// Residential setting for eligibility guidance.
enum ResidenceArea {
  rural('Rural / Village', 'கிராமப்புறம்'),
  urban('Urban / Town', 'நகர்ப்புறம்'),
  both('Both Rural & Urban', 'கிராமம் & நகரம்');

  const ResidenceArea(this.label, this.labelTa);
  final String label;
  final String labelTa;

  String localizedLabel(bool isTamil) => isTamil ? labelTa : label;
}

/// Profile input for the Savevia Eligibility Checker using age, income, occupation, and state.
class CitizenProfile {
  const CitizenProfile({
    required this.role,
    required this.incomeTier,
    required this.residenceArea,
    this.age = 25,
    this.annualIncomeLakhs,
    this.state = 'Tamil Nadu',
    this.needsFinancialSupport = true,
    this.needsSkillOrHealth = false,
  });

  final CitizenRole role;
  final IncomeTier incomeTier;
  final ResidenceArea residenceArea;
  final int age;
  final double? annualIncomeLakhs;
  final String state;
  final bool needsFinancialSupport;
  final bool needsSkillOrHealth;

  double get effectiveIncomeLakhs => annualIncomeLakhs ?? incomeTier.upperLakhs;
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
