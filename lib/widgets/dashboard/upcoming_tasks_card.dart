import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../core/constants/app_colors.dart';

/// Dashboard widget showing up to 3 incomplete upcoming tasks.
///
/// Reads from [TaskProvider.getUpcomingTasks] (which returns the first 3
/// incomplete tasks in list order). Renders a friendly empty state when all
/// tasks are complete. Intended to be embedded inside a [DashboardCard].
class UpcomingTasksCard extends StatelessWidget {
  const UpcomingTasksCard({super.key});

  @override
  Widget build(BuildContext context) {
    // listen: false — this widget is not expected to rebuild on task changes
    // (it's usually wrapped in a card that rebuilds from the parent)
    final provider = Provider.of<TaskProvider>(context, listen: false);
    final tasks = provider.getUpcomingTasks();

    // Empty state — shown when all tasks are done
    if (tasks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: const [
            Icon(Icons.check_circle_outline_rounded,
                color: AppColors.accentGreen, size: 20),
            SizedBox(width: 10),
            Text(
              'All caught up! No upcoming tasks.',
              style: TextStyle(
                  fontFamily: 'Nunito', color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    // Task list — capped at 3 items via getUpcomingTasks()
    return Column(
      children: tasks.take(3).map((task) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              // Colored icon container using the task's own color
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: task.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.task_alt_rounded, color: task.color, size: 20),
              ),
              const SizedBox(width: 12),

              // Title + time range
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${task.startTime.format(context)} – ${task.endTime.format(context)}',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Category badge colored with the task's own color
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: task.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  task.category,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: task.color,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
