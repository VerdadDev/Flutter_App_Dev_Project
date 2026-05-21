import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A generic card shell used by all dashboard section widgets.
///
/// Provides a consistent rounded surface with a section [title] and an
/// optional [trailing] widget (e.g. an "Edit" button or icon). The [child]
/// slot holds the card's content and is unrestricted, so any widget tree can
/// be embedded.
///
/// Dark-mode aware: uses [AppColors.cardDark] when the theme brightness is
/// dark, and [AppColors.surface] (white) in light mode.
class DashboardCard extends StatelessWidget {
  final String title;
  final Widget child;
  /// Optional widget shown on the right side of the title row (e.g. a button).
  final Widget? trailing;

  const DashboardCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: title on the left, optional trailing widget on the right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
