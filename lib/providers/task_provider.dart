import 'package:flutter/material.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';
import '../services/notification_service.dart';

/// State manager for the user's task list.
///
/// Acts as the single source of truth for [_tasks]. All mutations go through
/// this provider so the UI, the local database, and the notification scheduler
/// always stay in sync. Optimistic updates (mutate [_tasks] first, then
/// persist in the background) keep the UI feeling instant.
class TaskProvider with ChangeNotifier {
  final TaskRepository _repo = TaskRepository();

  List<Task> _tasks = [];
  bool _isLoading = false;
  /// Mirrors the value set by [SettingsProvider] so this provider knows whether
  /// to schedule/cancel notifications on task changes.
  bool _notificationsEnabled = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  // ── Notification Control ──────────────────────────────────────────────────

  /// Called by [SettingsProvider] when the user toggles the notifications
  /// setting. Cancels all pending notifications when turning off, and
  /// reschedules them for all incomplete tasks when turning on.
  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    if (!value) {
      NotificationService.cancelAll();
    } else {
      _rescheduleAll();
    }
  }

  // ── CRUD Operations ───────────────────────────────────────────────────────

  /// Loads all tasks for the current user from the repository (SQLite first,
  /// Firestore fallback on fresh install).
  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    _tasks = await _repo.getTasks();
    _isLoading = false;
    notifyListeners();
  }

  /// Adds [task] to the in-memory list immediately (optimistic), then persists
  /// it and schedules a notification if notifications are enabled.
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    notifyListeners();
    _repo.addTask(task);
    if (_notificationsEnabled) {
      await _schedule(task);
    }
  }

  /// Removes the task with [id] from memory, then deletes it from persistence
  /// and cancels its scheduled notification.
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    _repo.deleteTask(id);
    await NotificationService.cancelTask(id);
  }

  /// Replaces the in-memory task at the matching index, persists the change,
  /// and re-schedules the notification (first cancelling the old one).
  Future<void> updateTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
    notifyListeners();
    _repo.updateTask(task);
    await NotificationService.cancelTask(task.id);
    if (_notificationsEnabled) await _schedule(task);
  }

  /// Flips the [isDone] flag on the task with [id].
  ///
  /// Because [Task] is not truly immutable (it's a class, not a value type),
  /// a new instance is created to ensure the list reference changes and
  /// downstream `==` checks detect the mutation. Notifications are cancelled
  /// when a task is marked done and rescheduled when it is unchecked.
  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = _tasks[index];
    // Create a new Task instance with the flipped isDone value
    final updated = Task(
      id: task.id,
      title: task.title,
      description: task.description,
      category: task.category,
      repeatDays: task.repeatDays,
      startTime: task.startTime,
      endTime: task.endTime,
      repeat: task.repeat,
      isDone: !task.isDone,
      color: task.color,
    );

    _tasks[index] = updated;
    notifyListeners();
    _repo.updateTask(updated);

    if (updated.isDone) {
      // Task completed — no need to remind the user anymore
      await NotificationService.cancelTask(id);
    } else if (_notificationsEnabled) {
      // Task unchecked — reinstate the notification
      await _schedule(updated);
    }
  }

  // ── Notification Helpers ──────────────────────────────────────────────────

  /// Schedules a single notification for [task] at its start time.
  Future<void> _schedule(Task task) async {
    await NotificationService.scheduleTask(
      id: task.id,
      title: task.title,
      category: task.category,
      startTime: task.startTime,
    );
  }

  /// Reschedules notifications for every incomplete task. Called when the user
  /// enables notifications after previously having them off.
  Future<void> _rescheduleAll() async {
    for (final task in _tasks) {
      if (!task.isDone) await _schedule(task);
    }
  }

  // ── Guest Migration & Sync ────────────────────────────────────────────────

  /// Moves tasks saved under the 'guest' UID to [newUid] after registration,
  /// then reloads the task list so the UI reflects the migrated data.
  Future<int> migrateGuestTasks(String newUid) async {
    final count = await _repo.migrateGuestTasks(newUid);
    if (count > 0) await loadTasks();
    return count;
  }

  /// Pushes all local tasks to Firestore. Intended to be called when
  /// connectivity is restored after an offline session.
  Future<void> syncToFirebase() async {
    await _repo.syncLocalToFirebase();
  }

  // ── Utility ───────────────────────────────────────────────────────────────

  /// Clears the in-memory task list without touching persistence.
  /// Used during logout so the next user's tasks don't briefly appear.
  void clearTasks() {
    _tasks = [];
    notifyListeners();
  }

  /// Returns all tasks whose [Task.category] matches [category].
  List<Task> getByCategory(String category) {
    return _tasks.where((t) => t.category == category).toList();
  }

  /// Computes the fraction of tasks that are done (0.0–1.0).
  /// Returns 0 when there are no tasks to avoid division-by-zero.
  double getWeeklyProgress() {
    if (_tasks.isEmpty) return 0;
    final done = _tasks.where((t) => t.isDone).length;
    return done / _tasks.length;
  }

  /// Returns up to 3 incomplete tasks for the "Upcoming" dashboard card.
  List<Task> getUpcomingTasks() {
    return _tasks.where((t) => !t.isDone).take(3).toList();
  }
}
