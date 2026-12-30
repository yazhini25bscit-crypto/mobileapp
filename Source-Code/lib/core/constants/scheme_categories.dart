import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Categories of government welfare and citizen service schemes.
enum SchemeCategory {
  education(
    id: 'education',
    label: 'Education',
    labelTa: 'கல்வி',
    subtitle: 'Scholarships, tuition waivers & skill grants',
    icon: Icons.school_outlined,
    accentColor: AppColors.categoryEducation,
  ),
  agriculture(
    id: 'agriculture',
    label: 'Agriculture',
    labelTa: 'விவசாயம்',
    subtitle: 'Farmer income support, crop cover & irrigation aid',
    icon: Icons.agriculture_outlined,
    accentColor: AppColors.categoryAgriculture,
  ),
  healthcare(
    id: 'healthcare',
    label: 'Healthcare',
    labelTa: 'சுகாதாரம்',
    subtitle: 'Medical coverage, maternity & hospital cashless aid',
    icon: Icons.health_and_safety_outlined,
    accentColor: AppColors.categoryHealthcare,
  ),
  womenChild(
    id: 'women_child',
    label: 'Women',
    labelTa: 'பெண்கள் நலம்',
    subtitle: 'Savings plans, maternity & women empowerment',
    icon: Icons.woman_outlined,
    accentColor: AppColors.categoryWomenChild,
  ),
  employment(
    id: 'employment',
    label: 'Employment',
    labelTa: 'வேலைவாய்ப்பு',
    subtitle: 'Apprenticeships, job training & wage guarantees',
    icon: Icons.work_outline,
    accentColor: AppColors.categoryEmployment,
  ),
  housing(
    id: 'housing',
    label: 'Housing',
    labelTa: 'வீட்டு வசதி',
    subtitle: 'Home subsidies, urban/rural shelter & interest relief',
    icon: Icons.home_work_outlined,
    accentColor: AppColors.categoryHousing,
  ),
  seniors(
    id: 'seniors',
    label: 'Senior Citizen',
    labelTa: 'மூத்த குடிமக்கள்',
    subtitle: 'Monthly pensions, assistive devices & tax savings',
    icon: Icons.elderly_outlined,
    accentColor: AppColors.categorySeniors,
  ),
  enterprise(
    id: 'enterprise',
    label: 'MSME & Credit',
    labelTa: 'சிறு தொழில் கடன்',
    subtitle: 'Micro-loans, startup seed capital & artisan support',
    icon: Icons.storefront_outlined,
    accentColor: AppColors.categoryEnterprise,
  );

  const SchemeCategory({
    required this.id,
    required this.label,
    required this.labelTa,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String label;
  final String labelTa;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  String localizedLabel(bool isTamil) => isTamil ? labelTa : label;

  static SchemeCategory fromId(String id) {
    return SchemeCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => SchemeCategory.education,
    );
  }
}
