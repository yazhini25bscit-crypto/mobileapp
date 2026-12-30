import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Tracks where a citizen stands with a bookmarked government scheme.
enum BookmarkStatus {
  shortlisted(
    id: 'shortlisted',
    label: 'Shortlisted',
    description: 'Saved for eligibility review and comparison',
    icon: Icons.bookmark_outline,
    color: AppColors.info,
  ),
  preparing(
    id: 'preparing',
    label: 'Preparing Docs',
    description: 'Gathering required certificates and IDs',
    icon: Icons.folder_copy_outlined,
    color: AppColors.warning,
  ),
  applied(
    id: 'applied',
    label: 'Applied',
    description: 'Application submitted and awaiting verification',
    icon: Icons.task_alt_outlined,
    color: AppColors.success,
  );

  const BookmarkStatus({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final String description;
  final IconData icon;
  final Color color;

  static BookmarkStatus fromId(String id) {
    return BookmarkStatus.values.firstWhere(
      (s) => s.id == id,
      orElse: () => BookmarkStatus.shortlisted,
    );
  }
}
