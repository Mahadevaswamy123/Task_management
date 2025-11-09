import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:task_management/data/dao/task_dao.dart';
import 'package:task_management/data/models/task.dart';
import 'package:task_management/data/repository/task_repository.dart';

void main() {
  late TaskDao dao;
  late TaskRepository repo;

  setUp(() async {
    sqfliteFfiInit();
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);

    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        list_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        due_date TEXT,
        priority INTEGER NOT NULL,
        status INTEGER NOT NULL,
        tags TEXT
      );
    ''');

    dao = TaskDao()..testDb = db;
    repo = TaskRepository(dao);
  });

  test('Should insert and fetch tasks', () async {
    final task = Task.create(listId: 'L1', title: 'Repo Test');

    await repo.addTask(task);
    final tasks = await repo.getTasks('L1');

    expect(tasks.length, 1);
    expect(tasks.first.title, 'Repo Test');
  });
}
