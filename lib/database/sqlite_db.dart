import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Manages the single shared SQLite database instance for the app.
///
/// Uses a singleton [_db] so only one [Database] connection is opened during
/// the app's lifetime. Call [init] once at startup (in `main.dart`) to
/// pre-warm the connection; subsequent calls to [database] return the cached
/// instance immediately.
class SQLiteDB {
  static Database? _db;

  /// Returns the open [Database], initializing it first if necessary.
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  /// Constructs the on-device database path and opens (or creates) the file.
  /// [version] 2 triggers [_onUpgrade] for users coming from v1.
  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'studylist.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Creates the initial database schema on a fresh install.
  ///
  /// The `tasks` table stores one row per task. Times are split into hour and
  /// minute integer columns because SQLite has no native time type. Boolean
  /// flags (`isDone`, `repeat`) are stored as 0/1 integers. `color` holds the
  /// ARGB integer value of the Flutter [Color]. An index on `uid` speeds up
  /// per-user queries.
  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id          TEXT PRIMARY KEY,
        uid         TEXT NOT NULL DEFAULT '',
        title       TEXT NOT NULL DEFAULT '',
        description TEXT NOT NULL DEFAULT '',
        category    TEXT NOT NULL DEFAULT '',
        startHour   INTEGER NOT NULL DEFAULT 0,
        startMinute INTEGER NOT NULL DEFAULT 0,
        endHour     INTEGER NOT NULL DEFAULT 0,
        endMinute   INTEGER NOT NULL DEFAULT 0,
        repeatDays  TEXT NOT NULL DEFAULT '',
        repeat      INTEGER NOT NULL DEFAULT 0,
        isDone      INTEGER NOT NULL DEFAULT 0,
        color       INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('CREATE INDEX idx_tasks_uid ON tasks(uid)');
  }

  /// Applies incremental migrations when the database version increases.
  ///
  /// v1 → v2: added `uid`, time, and `repeat` columns. Uses
  /// [_addColumnIfMissing] so the migration is safe to run even if some columns
  /// were already present.
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      // Add missing columns from v1 → v2
      await _addColumnIfMissing(db, 'tasks', 'uid', "TEXT NOT NULL DEFAULT ''");
      await _addColumnIfMissing(
        db,
        'tasks',
        'startHour',
        'INTEGER NOT NULL DEFAULT 0',
      );
      await _addColumnIfMissing(
        db,
        'tasks',
        'startMinute',
        'INTEGER NOT NULL DEFAULT 0',
      );
      await _addColumnIfMissing(
        db,
        'tasks',
        'endHour',
        'INTEGER NOT NULL DEFAULT 0',
      );
      await _addColumnIfMissing(
        db,
        'tasks',
        'endMinute',
        'INTEGER NOT NULL DEFAULT 0',
      );
      await _addColumnIfMissing(
        db,
        'tasks',
        'repeat',
        'INTEGER NOT NULL DEFAULT 0',
      );

      // Create uid index if it doesn't exist
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_tasks_uid ON tasks(uid)',
      );
    }
  }

  /// Attempts to add a column to [table]; swallows the error if it already
  /// exists. SQLite does not support `ADD COLUMN IF NOT EXISTS`, so a try/catch
  /// is the idiomatic workaround.
  static Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    try {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    } catch (_) {
      // Column already exists — safe to ignore
    }
  }

  /// Call this once at app startup (in main.dart) to pre-warm the DB
  static Future<void> init() async {
    await database;
  }
}
