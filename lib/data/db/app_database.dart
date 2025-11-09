import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'migrations.dart';

class AppDatabase {
  static const _dbName = 'tasks.db';
  static const _dbVersion = 2; // ✅ versioning required

  static Database? _db;

  // Singleton instance
  static Future<Database> get instance async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await runCreateScripts(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await runMigrationScripts(db, oldVersion, newVersion);
      },
    );
  }

  static Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
