import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';

/// A simple list-based timeline showing all tasks with their time ranges and
/// repeat days.
///
/// This is a legacy/supplementary view — the primary weekly calendar view is
/// [WeeklyCalendar]. [Timeline] renders every task from [TaskProvider] without
/// date filtering, making it useful as a flat "all tasks" overview.
class Timeline extends StatelessWidget {
  const Timeline({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the task list so this widget rebuilds when tasks change
    final tasks = context.watch<TaskProvider>().tasks;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              "Weekly Timeline",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 10),

            // One ListTile per task showing title, time range, and repeat days
            ...tasks.map(
              (task) => ListTile(
                leading: Icon(Icons.access_time),

                title: Text(task.title),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // Formatted start–end time range
                    Text(
                      "${task.startTime.format(context)} - "
                      "${task.endTime.format(context)}",
                    ),

                    // Repeat-day chips (empty Wrap when task doesn't repeat)
                    Wrap(
                      spacing: 5,

                      children: task.repeatDays
                          .map((day) => Chip(label: Text(day)))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
