import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../core/constants/app_colors.dart';

/// Dashboard widget showing overall task completion progress.
///
/// Displays the completion percentage in three ways:
///  - A large numeric label (e.g. "73%")
///  - A circular progress ring in the corner
///  - A horizontal linear progress bar at the bottom
///
/// Rebuilds automatically whenever [TaskProvider] notifies listeners (e.g.
/// when a task is toggled done). Intended to be embedded inside a
/// [DashboardCard].
class WeeklyProgressCard extends StatelessWidget {
  const WeeklyProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    // listen: true (default) — rebuilds when TaskProvider notifies
    final provider = Provider.of<TaskProvider>(context);
    final progress = provider.getWeeklyProgress(); // 0.0 – 1.0
    final pct = (progress * 100).toStringAsFixed(0); // e.g. "73"

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left: large percentage label + description
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$pct%',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const Text(
                  'of weekly tasks completed',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            // Right: circular progress indicator with percentage label inside
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6,
                    backgroundColor: AppColors.border,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                  Text(
                    '$pct',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Bottom linear progress bar — provides an at-a-glance fill indicator
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}
