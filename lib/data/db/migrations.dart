import 'package:sqflite/sqflite.dart';

// ✅ Version 1 schema (initial tables)
Future<void> runCreateScripts(Database db) async {
  await db.execute('''
    CREATE TABLE task_lists (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      created_at TEXT NOT NULL
    );
  ''');

  await db.execute('''
    CREATE TABLE tasks (
      id TEXT PRIMARY KEY,
      list_id TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT,
      due_date TEXT,
      priority INTEGER NOT NULL,
      status INTEGER NOT NULL,
      tags TEXT,
      archived INTEGER NOT NULL DEFAULT 0 ,
      FOREIGN KEY (list_id) REFERENCES task_lists(id) ON DELETE CASCADE
    );
  ''');
}

// ✅ Migration example: version 1 → version 2
Future<void> runMigrationScripts(
  Database db,
  int oldVersion,
  int newVersion,
) async {
  if (oldVersion < 2) {
    await db.execute(
      'ALTER TABLE tasks ADD COLUMN archived INTEGER DEFAULT 0;',
    );
  }
}
