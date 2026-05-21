import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../pages/edit_task_page.dart';
import '../../core/constants/app_colors.dart';

/// A swipeable, tappable card representing a single [Task] in the task list.
///
/// Features:
///  - **Swipe-to-delete**: swiping from right to left reveals a delete
///    background and triggers [TaskProvider.deleteTask].
///  - **Checkbox**: tapping the animated checkbox calls [TaskProvider.toggleTask],
///    striking through the title and dimming the text when done.
///  - **Overflow menu**: the ⋮ icon exposes "Edit" (pushes [EditTaskPage]) and
///    "Delete" options.
///  - **Repeat day chips**: up to 4 day abbreviations are shown in the footer
///    when the task has repeat days.
///  - **Left color bar**: a 4 px colored border on the left edge uses the
///    task's own color as a visual category indicator.
class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      // Key must be unique per task so Flutter tracks dismissals correctly
      key: Key(task.id),
      direction: DismissDirection.endToStart, // swipe left to delete
      // Red delete background revealed during the swipe
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.accent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_rounded, color: AppColors.accent, size: 24),
      ),
      onDismissed: (_) {
        Provider.of<TaskProvider>(context, listen: false).deleteTask(task.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          // Left color bar uses the task's accent color as a category indicator
          border: Border(left: BorderSide(color: task.color, width: 4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header row: checkbox + title + category badge + menu ────
              Row(
                children: [
                  // Animated checkbox — fills with the task color when done
                  GestureDetector(
                    onTap: () => Provider.of<TaskProvider>(context, listen: false)
                        .toggleTask(task.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: task.isDone ? task.color : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: task.isDone
                              ? task.color
                              : AppColors.textDisabled,
                          width: 2,
                        ),
                      ),
                      child: task.isDone
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 14)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Task title — struck through and dimmed when done
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone ? AppColors.textDisabled : null,
                      ),
                    ),
                  ),

                  // Category badge — tinted with the task's accent color
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: task.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      task.category,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: task.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Overflow menu for edit / delete actions
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded,
                        size: 18, color: AppColors.textSecondary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    onSelected: (val) {
                      if (val == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => EditTaskPage(task: task)),
                        );
                      } else if (val == 'delete') {
                        Provider.of<TaskProvider>(context, listen: false)
                            .deleteTask(task.id);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 10),
                            Text('Edit',
                                style: TextStyle(fontFamily: 'Nunito')),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded,
                                size: 18, color: AppColors.accent),
                            SizedBox(width: 10),
                            Text('Delete',
                                style: TextStyle(
                                    fontFamily: 'Nunito',
                                    color: AppColors.accent)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // ── Optional description (hidden when empty) ─────────────────
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],

              // ── Footer row: time range + repeat day chips ────────────────
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time_rounded,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    '${task.startTime.format(context)} – ${task.endTime.format(context)}',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),

                  // Show up to 4 repeat-day abbreviation chips
                  if (task.repeatDays.isNotEmpty)
                    Row(
                      children: task.repeatDays.take(4).map((day) {
                        return Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: task.color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            day.substring(0, 2), // e.g. "Mo", "Tu"
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: task.color,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
