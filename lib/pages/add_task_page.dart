import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task/repeat_days_selector.dart';
import '../widgets/task/task_color_picker.dart';
import '../core/constants/app_colors.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String category = "Schedule";
  List<String> repeatDays = [];
  bool repeat = false;
  TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 9, minute: 0);
  Color selectedColor = AppColors.primary;

  // Reminder
  bool reminderEnabled = false;
  TimeOfDay? reminderTime;

  final categories = ["Schedule", "Assignment", "Activity", "Project"];
  final Map<String, Color> catColors = {
    "Schedule": AppColors.schedule,
    "Assignment": AppColors.assignment,
    "Activity": AppColors.activity,
    "Project": AppColors.project,
  };

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _scheduleReminder(String taskId, String taskTitle) async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Manila'));

    final plugin = FlutterLocalNotificationsPlugin();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    await plugin.initialize(
      settings: const InitializationSettings(android: androidSettings),
      onDidReceiveNotificationResponse: (_) {},
    );

    // Request permission
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission();
    if (granted != true) return;

    final now = tz.TZDateTime.now(tz.local);
    final time = reminderTime ?? startTime;
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduled.isBefore(now)) return;

    final notifId = taskId.hashCode.abs() % 100000;

    final canExact = await android?.canScheduleExactNotifications() ?? false;

    await plugin.zonedSchedule(
      id: notifId,
      title: '📚 $taskTitle',
      body: reminderTime != null
          ? 'Reminder: $category task starts at ${startTime.format(context)}'
          : '$category task is starting now',
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          'Task Reminders',
          channelDescription: 'Reminders for your scheduled tasks',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: Color(0xFF3B5BDB),
        ),
      ),
      androidScheduleMode: canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('New Task'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton(
              onPressed: _saveTask,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Section(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Task Title'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleController,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Complete Chapter 5 Review',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('Description'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    style: const TextStyle(fontFamily: 'Nunito', fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Add details about this task...',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _Section(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Category'),
                  const SizedBox(height: 12),
                  Row(
                    children: categories.map((cat) {
                      final isSelected = category == cat;
                      final color = catColors[cat] ?? AppColors.primary;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            category = cat;
                            selectedColor = color;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color
                                  : color.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              cat,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : color,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _Section(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Schedule'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _TimePickerTile(
                          label: 'Start',
                          time: startTime,
                          onTap: () async {
                            final p = await showTimePicker(
                              context: context,
                              initialTime: startTime,
                            );
                            if (p != null) setState(() => startTime = p);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TimePickerTile(
                          label: 'End',
                          time: endTime,
                          onTap: () async {
                            final p = await showTimePicker(
                              context: context,
                              initialTime: endTime,
                            );
                            if (p != null) setState(() => endTime = p);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Repeat',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Switch.adaptive(
                        value: repeat,
                        activeColor: AppColors.primary,
                        onChanged: (v) => setState(() => repeat = v),
                      ),
                    ],
                  ),
                  if (repeat) ...[
                    const SizedBox(height: 12),
                    _sectionLabel('Repeat Days'),
                    const SizedBox(height: 8),
                    RepeatDaysSelector(
                      selectedDays: repeatDays,
                      onToggle: (day) => setState(() {
                        if (repeatDays.contains(day)) {
                          repeatDays.remove(day);
                        } else {
                          repeatDays.add(day);
                        }
                      }),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            _Section(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Task Color'),
                  const SizedBox(height: 12),
                  TaskColorPicker(
                    selectedColor: selectedColor,
                    onSelect: (c) => setState(() => selectedColor = c),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w800,
      fontSize: 13,
      color: AppColors.textSecondary,
      letterSpacing: 0.5,
    ),
  );

  Future<void> _saveTask() async {
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a task title'),
          backgroundColor: AppColors.accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final taskId = const Uuid().v4();
    final task = Task(
      id: taskId,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      category: category,
      repeatDays: repeatDays,
      startTime: startTime,
      endTime: endTime,
      repeat: repeat,
      color: selectedColor,
    );

    Provider.of<TaskProvider>(context, listen: false).addTask(task);

    // Schedule reminder independently — directly from this page
    if (reminderEnabled) {
      await _scheduleReminder(taskId, task.title);
    }

    if (mounted) Navigator.pop(context);
  }
}


class _Section extends StatelessWidget {
  final Widget child;
  const _Section({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TimePickerTile extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;
  final Color? color;

  const _TimePickerTile({
    required this.label,
    required this.time,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: c.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time.format(context),
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: c,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
