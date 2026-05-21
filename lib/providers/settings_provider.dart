import 'package:flutter/material.dart';
import '../services/notification_service.dart';

/// Manages global app settings: theme mode and push-notification permission.
///
/// Settings are kept in memory only (no persistence across restarts in this
/// version). The [onNotificationsToggled] callback bridges this provider to
/// [TaskProvider] so enabling/disabling notifications also reschedules or
/// cancels task reminders.
class SettingsProvider with ChangeNotifier {
  bool _isDark = false;
  bool _notificationsEnabled = false;

  bool get isDark => _isDark;
  bool get notificationsEnabled => _notificationsEnabled;

  /// Injected by [main.dart] after construction. Called with the new
  /// notifications state so [TaskProvider] can react (reschedule or cancel).
  void Function(bool)? onNotificationsToggled;

  /// Toggles between light and dark theme.
  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }

  /// Requests the necessary OS permissions and then toggles notifications on or
  /// off.
  ///
  /// When turning ON:
  ///  1. Requests the standard notification permission (Android 13+).
  ///  2. Requests exact-alarm permission if not already granted (needed for
  ///     precise start-time reminders on Android 12+).
  ///  3. Aborts silently if the user denies the standard permission.
  ///
  /// When turning OFF:
  ///  - Cancels all pending notifications via [NotificationService].
  Future<void> toggleNotifications() async {
    if (!_notificationsEnabled) {
      // Turning ON — request notification permission first
      final granted = await NotificationService.requestPermission();
      if (!granted) {
        notifyListeners(); // keep UI in sync even if nothing changed
        return;
      }

      await NotificationService.requestExactAlarmPermission();
      _notificationsEnabled = true;
    } else {
      _notificationsEnabled = false;
      await NotificationService.cancelAll();
    }

    // Inform TaskProvider so it can reschedule or cancel task notifications
    onNotificationsToggled?.call(_notificationsEnabled);
    notifyListeners();
  }
}
