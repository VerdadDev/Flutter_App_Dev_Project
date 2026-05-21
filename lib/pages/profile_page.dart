import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../core/constants/app_colors.dart';

/// Read-only profile summary page.
///
/// Displays the current user's name, email, and three derived task statistics
/// (total, completed, pending). All data is pulled live from [AuthProvider]
/// and [TaskProvider] — no local state needed.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final tasks = Provider.of<TaskProvider>(context);

    // Derive counts from the live task list
    final total = tasks.tasks.length;
    final done = tasks.tasks.where((t) => t.isDone).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar placeholder — uses gradient + icon when no photo is set
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryLight]),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 48),
            ),
            const SizedBox(height: 16),

            // Display name — falls back to 'Student' for unauthenticated users
            Text(
              auth.name.isNotEmpty ? auth.name : 'Student',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(auth.email,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),

            // Role badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Student Productivity User',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Three stat cards displayed side-by-side
            Row(
              children: [
                _StatCard(
                    label: 'Total Tasks',
                    value: '$total',
                    color: AppColors.primary),
                const SizedBox(width: 12),
                _StatCard(
                    label: 'Completed',
                    value: '$done',
                    color: AppColors.accentGreen),
                const SizedBox(width: 12),
                _StatCard(
                    label: 'Pending',
                    value: '${total - done}',
                    color: AppColors.accentAmber),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A single coloured stat tile used in [ProfilePage].
///
/// Uses [Expanded] so the three cards share available width equally without
/// hardcoded sizes.
class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            // Large coloured number
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 24,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            // Label below the number
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
