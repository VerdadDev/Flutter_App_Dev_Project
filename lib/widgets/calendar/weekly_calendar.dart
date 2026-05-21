import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../core/constants/app_colors.dart';

/// An interactive weekly calendar that lets the user browse days and see
/// tasks scheduled for each day.
///
/// Layout (top to bottom):
///  1. [_MonthNav] — month/year label with prev/next week arrows.
///  2. Day strip — 7 tappable day columns (Mon–Sun). The selected day is
///     highlighted in primary blue; today gets a subtle outline.
///  3. Task list — either [_TaskRow] items for the selected day or an
///     [_EmptyDay] placeholder.
///
/// Task filtering:
///  - Repeating tasks appear on days listed in [Task.repeatDays].
///  - Non-repeating tasks appear on every day (they are "always visible"
///    until completed).
///  - Tasks are sorted ascending by start time for each day.
class WeeklyCalendar extends StatefulWidget {
  const WeeklyCalendar({super.key});

  @override
  State<WeeklyCalendar> createState() => _WeeklyCalendarState();
}

class _WeeklyCalendarState extends State<WeeklyCalendar> {
  late DateTime _selectedDate;
  late DateTime _weekStart; // always a Monday

  /// Maps [DateTime.weekday] (1–7) to the short label stored in
  /// [Task.repeatDays] (e.g. 1 → 'Mon').
  static const _dayLabel = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  @override
  void initState() {
    super.initState();
    _selectedDate = _today();
    _weekStart = _mondayOf(_selectedDate);
  }

  /// Returns today's date with time stripped (midnight).
  DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Returns the Monday of the week containing [d].
  DateTime _mondayOf(DateTime d) {
    return d.subtract(Duration(days: d.weekday - 1));
  }

  /// Navigates to the previous week and selects its Monday.
  void _prevWeek() => setState(() {
    _weekStart = _weekStart.subtract(const Duration(days: 7));
    _selectedDate = _weekStart;
  });

  /// Navigates to the next week and selects its Monday.
  void _nextWeek() => setState(() {
    _weekStart = _weekStart.add(const Duration(days: 7));
    _selectedDate = _weekStart;
  });

  /// Generates the 7 [DateTime]s for the current week (Mon–Sun).
  List<DateTime> get _weekDays =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  /// Returns tasks visible on [date], filtered by repeat rules and sorted by
  /// start time.
  List<Task> _tasksForDate(List<Task> all, DateTime date) {
    final label = _dayLabel[date.weekday]!;
    return all.where((t) {
      // Repeating tasks: show only on their selected days
      if (t.repeat) return t.repeatDays.contains(label);
      // Non-repeating tasks: always visible across all days
      return true;
    }).toList()
      ..sort((a, b) {
        // Sort ascending by total minutes since midnight
        final aMin = a.startTime.hour * 60 + a.startTime.minute;
        final bMin = b.startTime.hour * 60 + b.startTime.minute;
        return aMin.compareTo(bMin);
      });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().tasks;
    final dayTasks = _tasksForDate(tasks, _selectedDate);
    final today = _today();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // ── Month / week navigation header ──────────────────────────────────
        _MonthNav(weekStart: _weekStart, onPrev: _prevWeek, onNext: _nextWeek),
        const SizedBox(height: 14),

        // ── Day strip (Mon–Sun) ──────────────────────────────────────────────
        Row(
          children: _weekDays.map((day) {
            final isSelected = day == _selectedDate;
            final isToday = day == today;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedDate = day),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    // Selected day: solid primary fill
                    // Today (unselected): faint primary tint + outline
                    // Other days: transparent
                    color: isSelected
                        ? AppColors.primary
                        : isToday
                        ? AppColors.primary.withOpacity(0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: isToday && !isSelected
                        ? Border.all(
                            color: AppColors.primary.withOpacity(0.3))
                        : null,
                  ),
                  child: Column(
                    children: [
                      // Day label (e.g. "Mon")
                      Text(
                        _dayLabel[day.weekday]!,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Day number
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Colored dot(s) indicating tasks exist for this day
                      _DotIndicator(
                        tasks: _tasksForDate(tasks, day),
                        isSelected: isSelected,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // ── Task list for the selected day ───────────────────────────────────
        if (dayTasks.isEmpty)
          _EmptyDay(date: _selectedDate, today: today)
        else
          ...dayTasks.map((t) => _TaskRow(task: t)),
      ],
    );
  }
}


/// Navigation header showing the current month (and year) with prev/next
/// week arrow buttons.
class _MonthNav extends StatelessWidget {
  final DateTime weekStart;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _MonthNav({
    required this.weekStart,
    required this.onPrev,
    required this.onNext,
  });

  /// Builds the label. Shows a single month when the week falls entirely within
  /// one month (e.g. "May 2026"), or a range when it spans two
  /// (e.g. "May – Jun 2026").
  String get _label {
    final end = weekStart.add(const Duration(days: 6));
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    if (weekStart.month == end.month) {
      return '${months[weekStart.month - 1]} ${weekStart.year}';
    }
    return '${months[weekStart.month - 1]} – ${months[end.month - 1]} ${end.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          _label,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        _NavBtn(icon: Icons.chevron_left_rounded, onTap: onPrev),
        const SizedBox(width: 4),
        _NavBtn(icon: Icons.chevron_right_rounded, onTap: onNext),
      ],
    );
  }
}

/// A small circular icon button used for week navigation arrows.
class _NavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.primary),
      ),
    );
  }
}


/// Renders up to 3 small colored dots below each day in the calendar strip.
///
/// Each dot uses the corresponding task's accent color. When the day is
/// selected, all dots turn semi-transparent white to remain visible against
/// the blue background.
class _DotIndicator extends StatelessWidget {
  final List<Task> tasks;
  final bool isSelected;
  const _DotIndicator({required this.tasks, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    // Reserve the same height even when empty so the strip rows don't shift
    if (tasks.isEmpty) return const SizedBox(height: 6);
    // show up to 3 colored dots
    final dots = tasks.take(3).toList();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: dots
          .map(
            (t) => Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.8)
                    : t.color,
                shape: BoxShape.circle,
              ),
            ),
          )
          .toList(),
    );
  }
}


/// Displays a single task row in the day's task list.
///
/// Shows a vertical color bar, the task title (struck through if done), the
/// start–end time, and a small category chip. Completed tasks also get a green
/// check icon on the right.
class _TaskRow extends StatelessWidget {
  final Task task;
  const _TaskRow({required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: task.color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: task.color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Vertical color bar — visual category indicator
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: task.color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),

          // Title + time range
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    // Strike through completed tasks
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${_fmt(task.startTime)} – ${_fmt(task.endTime)}',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Category chip
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: task.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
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

          // Green check icon for completed tasks
          if (task.isDone) ...[
            const SizedBox(width: 8),
            Icon(Icons.check_circle_rounded,
                color: AppColors.accentGreen, size: 18),
          ],
        ],
      ),
    );
  }

  /// Formats a [TimeOfDay] as "H:MM AM/PM" (e.g. "9:05 AM").
  String _fmt(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }
}


/// Placeholder shown when the selected day has no tasks.
///
/// The message adjusts slightly depending on whether the selected day is today
/// or a different day.
class _EmptyDay extends StatelessWidget {
  final DateTime date;
  final DateTime today;
  const _EmptyDay({required this.date, required this.today});

  @override
  Widget build(BuildContext context) {
    final isToday = date == today;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Icon(
              Icons.event_available_rounded,
              size: 48,
              color: AppColors.primary.withOpacity(0.25),
            ),
            const SizedBox(height: 12),
            Text(
              isToday ? 'No tasks for today' : 'No tasks this day',
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add a task to see it here',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
