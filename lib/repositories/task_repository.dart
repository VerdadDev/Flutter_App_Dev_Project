import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';
import '../database/task_table.dart';
import '../services/firebase_service.dart';

/// Mediates between the local SQLite store ([TaskTable]) and the remote
/// Firestore store ([FirebaseService]).
///
/// Strategy:
///  - Reads are served from SQLite first; Firestore is only consulted on a
///    fresh install (empty local store).
///  - Writes go to SQLite synchronously and to Firestore in a fire-and-forget
///    manner via [_sync] so the UI is never blocked by network latency.
///  - Unauthenticated ("guest") users are supported; their tasks are stored
///    under uid = 'guest' and migrated to the real uid on registration.
class TaskRepository {
  /// Returns 'guest' when no user is signed in, keeping all code paths uniform.
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  // ── GET ───────────────────────────────────────────────────────────────────
  /// Loads tasks for the current user.
  ///
  /// If SQLite already has rows, returns them without hitting the network.
  /// On a fresh install (empty local DB) and when signed in, pulls from
  /// Firestore and caches the results locally so subsequent launches are fast.
  Future<List<Task>> getTasks() async {
    final local = await TaskTable.getTasks(_uid);
    if (local.isNotEmpty) {
      return local.map((e) => Task.fromMap(e)).toList();
    }

    // Fresh install — pull from Firebase if logged in
    if (_uid != 'guest') {
      try {
        final cloud = await FirebaseService.getTasks(_uid);
        for (final t in cloud) {
          await TaskTable.insertTask({...t, 'uid': _uid});
        }
        return cloud.map((e) => Task.fromMap(e)).toList();
      } catch (_) {}
    }
    return [];
  }

  // ── ADD ───────────────────────────────────────────────────────────────────
  /// Inserts [task] locally and, if signed in, syncs to Firestore in the
  /// background.
  Future<void> addTask(Task task) async {
    final map = {...task.toMap(), 'uid': _uid};
    await TaskTable.insertTask(map);
    if (_uid != 'guest') {
      _sync(() => FirebaseService.addTask(_uid, map));
    }
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  /// Updates [task] locally and syncs to Firestore in the background.
  Future<void> updateTask(Task task) async {
    final map = {...task.toMap(), 'uid': _uid};
    await TaskTable.updateTask(map);
    if (_uid != 'guest') {
      _sync(() => FirebaseService.updateTask(_uid, map));
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  /// Deletes task [id] locally and syncs the deletion to Firestore in the
  /// background.
  Future<void> deleteTask(String id) async {
    await TaskTable.deleteTask(id);
    if (_uid != 'guest') {
      _sync(() => FirebaseService.deleteTask(_uid, id));
    }
  }

  // ── MIGRATE GUEST TASKS → real account ───────────────────────────────────
  /// Called right after registration. Finds all tasks saved as 'guest' in
  /// SQLite, reassigns them to [newUid], and syncs them to Firestore.
  ///
  /// Returns the number of tasks migrated so the caller can decide whether to
  /// reload the task list.
  Future<int> migrateGuestTasks(String newUid) async {
    final guestTasks = await TaskTable.getTasks('guest');
    if (guestTasks.isEmpty) return 0;

    for (final taskMap in guestTasks) {
      final migrated = {...taskMap, 'uid': newUid};
      // Save under new uid in SQLite
      await TaskTable.insertTask(migrated);
      // Sync to Firebase in background
      _sync(() => FirebaseService.addTask(newUid, migrated));
    }

    // Remove old guest tasks from SQLite
    await TaskTable.deleteAllForUser('guest');

    return guestTasks.length;
  }

  // ── SYNC UNSYNCED LOCAL TASKS → Firebase (call when wifi restored) ────────
  /// Re-pushes every local task to Firestore. Intended to be called when
  /// connectivity is restored after an offline session to close any gaps caused
  /// by previously failed [_sync] calls.
  Future<void> syncLocalToFirebase() async {
    if (_uid == 'guest') return; // nothing to sync for unauthenticated users
    try {
      final local = await TaskTable.getTasks(_uid);
      for (final taskMap in local) {
        _sync(() => FirebaseService.addTask(_uid, taskMap));
      }
    } catch (_) {}
  }

  // ── CLEAR LOCAL ON LOGOUT ─────────────────────────────────────────────────
  /// Removes all local tasks for the current user. Called on logout so the
  /// next user starts with a clean slate.
  Future<void> clearLocal() async {
    await TaskTable.deleteAllForUser(_uid);
  }

  // ── Fire-and-forget ───────────────────────────────────────────────────────
  /// Runs [action] without awaiting it and silently swallows any errors.
  ///
  /// This lets Firestore writes happen in the background without blocking the
  /// UI or bubbling network errors to the user for non-critical sync operations.
  void _sync(Future<void> Function() action) {
    action().catchError((_) {});
  }
}
