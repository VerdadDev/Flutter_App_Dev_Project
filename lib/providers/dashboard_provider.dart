import 'package:flutter/material.dart';

/// Holds aggregated dashboard statistics for display in summary widgets.
///
/// Note: In the current implementation the dashboard stats (completed /
/// pending task counts) are computed directly from [TaskProvider] in the
/// relevant widgets. This provider exists as a dedicated place to store and
/// update those counts if a decoupled push-update model is preferred in the
/// future (e.g. updating the dashboard without rebuilding the full task list).
class DashboardProvider with ChangeNotifier {
  int completedTasks = 0;

  int pendingTasks = 0;

  /// Updates both counters atomically and notifies listeners in one rebuild.
  void updateDashboard({required int completed, required int pending}) {
    completedTasks = completed;
    pendingTasks = pending;

    notifyListeners();
  }
}
