import 'package:cloud_firestore/cloud_firestore.dart';

/// Thin wrapper around Firestore that provides typed CRUD operations for tasks.
///
/// Each user's tasks live at: `users/{uid}/tasks/{taskId}` — a sub-collection
/// under their user document. This structure keeps data isolated per user and
/// allows Firestore security rules to be written simply as "allow read/write
/// if request.auth.uid == userId".
class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Returns a reference to the `tasks` sub-collection for [uid].
  /// Centralizing this avoids repeating the path string across methods.
  static CollectionReference _tasksRef(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  /// Writes [task] to Firestore, using the task's own `id` as the document ID.
  /// Uses `set` (not `add`) so the document ID is deterministic and can be
  /// referenced later for updates and deletes.
  static Future<void> addTask(String uid, Map<String, dynamic> task) async {
    await _tasksRef(uid).doc(task['id']).set(task);
  }

  /// Fetches all task documents for [uid] and returns them as raw maps.
  /// Called only on a fresh install when local SQLite is empty.
  static Future<List<Map<String, dynamic>>> getTasks(String uid) async {
    final snapshot = await _tasksRef(uid).get();
    return snapshot.docs
        .map((doc) => doc.data() as Map<String, dynamic>)
        .toList();
  }

  /// Partially updates an existing Firestore document. Uses `update` rather
  /// than `set` to avoid overwriting any fields that might exist on the server
  /// but are absent from [task].
  static Future<void> updateTask(String uid, Map<String, dynamic> task) async {
    await _tasksRef(uid).doc(task['id']).update(task);
  }

  /// Permanently deletes the Firestore document for task [id].
  static Future<void> deleteTask(String uid, String id) async {
    await _tasksRef(uid).doc(id).delete();
  }
}
