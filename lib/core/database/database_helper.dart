import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  static const String _databaseName = 'invigil_app.db';
  static const int _databaseVersion = 2;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = p.join(databasePath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await createAllTables(db);
  }

  /// Creates all application tables. Used on first open and after a full reset.
  Future<void> createAllTables(Database db) async {
    await db.execute('''
      CREATE TABLE exam_periods (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        academic_year TEXT NOT NULL,
        semester TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE invigilators (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        designation TEXT NOT NULL,
        designation_group TEXT NOT NULL CHECK(designation_group IN ('senior_member','invigilation_assistant','support_staff')),
        faculty TEXT,
        biometric_id TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE venues (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        block TEXT,
        campus TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sessions (
        id TEXT PRIMARY KEY,
        exam_period_id TEXT NOT NULL REFERENCES exam_periods(id),
        venue_id TEXT NOT NULL REFERENCES venues(id),
        date TEXT NOT NULL,
        slot TEXT NOT NULL,
        recorded_by_device TEXT NOT NULL,
        opened_at TEXT NOT NULL,
        saved_at TEXT,
        synced_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance_records (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL REFERENCES sessions(id),
        invigilator_id TEXT NOT NULL REFERENCES invigilators(id),
        status TEXT NOT NULL DEFAULT 'present',
        marked_at TEXT NOT NULL,
        marked_by_device TEXT NOT NULL,
        biometric_id TEXT,
        is_superseded INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE audit_logs (
        id TEXT PRIMARY KEY,
        attendance_record_id TEXT NOT NULL REFERENCES attendance_records(id),
        action TEXT NOT NULL,
        reason TEXT NOT NULL,
        screenshot_url TEXT NOT NULL,
        edited_by_device TEXT NOT NULL,
        edited_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE venue_invigilator_affinity (
        id TEXT PRIMARY KEY,
        invigilator_id TEXT NOT NULL REFERENCES invigilators(id),
        venue_id TEXT NOT NULL REFERENCES venues(id),
        session_count INTEGER NOT NULL DEFAULT 0,
        last_seen_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE(invigilator_id, venue_id)
      )
    ''');
  }

  /// Deletes the database file and clears the cached [Database] handle.
  /// The next [database] access will recreate an empty database at v2.
  Future<void> resetAllData() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    final databasePath = await getDatabasesPath();
    final path = p.join(databasePath, _databaseName);
    await deleteDatabase(path);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Version 2 adds a designation_group CHECK constraint for new installs only.
    // Existing v1 rows are valid and SQLite cannot add this constraint in place
    // without rebuilding the table, so no migration is required for this case.
  }
}

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});
