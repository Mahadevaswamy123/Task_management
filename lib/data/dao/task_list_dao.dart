import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/task_list.dart';

class TaskListDao {
  Future<Database> get _db async => await AppDatabase.instance;

  // Create new list
  Future<void> insertList(TaskList list) async {
    final db = await _db;
    await db.insert(
      'task_lists',
      list.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all lists
  Future<List<TaskList>> getLists() async {
    final db = await _db;
    final data = await db.query('task_lists', orderBy: 'created_at DESC');
    return data.map((e) => TaskList.fromMap(e)).toList();
  }

  // Rename list
  Future<void> updateList(TaskList list) async {
    final db = await _db;
    await db.update(
      'task_lists',
      list.toMap(),
      where: 'id = ?',
      whereArgs: [list.id],
    );
  }

  Future<void> updateListName(String id, String newName) async {
    final db = await _db;
    await db.update(
      'task_lists',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete list (tasks removed via FK cascade)
  Future<void> deleteList(String id) async {
    final db = await _db;
    await db.delete('task_lists', where: 'id = ?', whereArgs: [id]);
  }
}
