import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/task.dart';

class TaskDao {
  Database? testDb; // for testing only
  Future<Database> get _db async => testDb ?? await AppDatabase.instance;

  // Insert task
  Future<void> insertTask(Task task) async {
    final db = await _db;
    await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get tasks for a given list
  Future<List<Task>> getTasksByList(String listId) async {
    final db = await _db;
    final data = await db.query(
      'tasks',
      where: 'list_id = ?',
      whereArgs: [listId],
      orderBy: 'due_date ASC',
    );
    return data.map((e) => Task.fromMap(e)).toList();
  }

  // Update task (toggle status, edit fields)
  Future<void> updateTask(Task task) async {
    final db = await _db;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // Delete task
  Future<void> deleteTask(String id) async {
    final db = await _db;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // Search title + tags
  Future<List<Task>> searchTasks(String query) async {
    final db = await _db;
    final data = await db.query(
      'tasks',
      where: "(title LIKE ? OR tags LIKE ?) ",
      whereArgs: ['%$query%', '%$query%'],
    );
    return data.map((e) => Task.fromMap(e)).toList();
  }

  Future<List<Task>> search(String q) async {
    final db = await _db;
    final maps = await db.query(
      'tasks',
      where: 'title LIKE ? OR description LIKE ?',
      whereArgs: ['%$q%', '%$q%'],
      orderBy: 'due_date ASC',
    );
    return maps.map(Task.fromMap).toList();
  }

  // Filter by status
  Future<List<Task>> filterByStatus(String listId, int statusIndex) async {
    final db = await _db;
    final data = await db.query(
      'tasks',
      where: 'list_id = ? AND status = ? ',
      whereArgs: [listId, statusIndex],
    );
    return data.map((e) => Task.fromMap(e)).toList();
  }
}
