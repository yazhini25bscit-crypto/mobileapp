import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Categories of government welfare and citizen service schemes.
enum SchemeCategory {
  education(
    id: 'education',
    label: 'Education',
    subtitle: 'Scholarships, tuition waivers & skill grants',
    icon: Icons.school_outlined,
    accentColor: AppColors.categoryEducation,
  ),
  healthcare(
    id: 'healthcare',
    label: 'Healthcare',
    subtitle: 'Medical coverage, maternity & hospital cashless aid',
    icon: Icons.health_and_safety_outlined,
    accentColor: AppColors.categoryHealthcare,
  ),
  housing(
    id: 'housing',
    label: 'Housing',
    subtitle: 'Home subsidies, urban/rural shelter & interest relief',
    icon: Icons.home_work_outlined,
    accentColor: AppColors.categoryHousing,
  ),
  agriculture(
    id: 'agriculture',
    label: 'Agriculture',
    subtitle: 'Farmer income support, crop cover & irrigation aid',
    icon: Icons.agriculture_outlined,
    accentColor: AppColors.categoryAgriculture,
  ),
  womenChild(
    id: 'women_child',
    label: 'Women & Child',
    subtitle: 'Savings plans, nutrition & safety empowerment',
    icon: Icons.family_restroom_outlined,
    accentColor: AppColors.categoryWomenChild,
  ),
  enterprise(
    id: 'enterprise',
    label: 'MSME & Credit',
    subtitle: 'Micro-loans, startup seed capital & artisan support',
    icon: Icons.storefront_outlined,
    accentColor: AppColors.categoryEnterprise,
  ),
  seniors(
    id: 'seniors',
    label: 'Senior Citizens',
    subtitle: 'Monthly pensions, assistive devices & tax savings',
    icon: Icons.elderly_outlined,
    accentColor: AppColors.categorySeniors,
  ),
  employment(
    id: 'employment',
    label: 'Employment',
    subtitle: 'Apprenticeships, job training & wage guarantees',
    icon: Icons.work_outline,
    accentColor: AppColors.categoryEmployment,
  );

  const SchemeCategory({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  static SchemeCategory fromId(String id) {
    return SchemeCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => SchemeCategory.education,
    );
  }
}
