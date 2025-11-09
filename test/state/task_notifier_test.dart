import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/data/dao/task_dao.dart';
import 'package:task_management/data/models/task.dart';
import 'package:task_management/data/repository/task_repository.dart';
import 'package:task_management/state/task_provider.dart';

/// ✅ A simple in-memory fake repository (no SQLite)
class FakeRepo extends TaskRepository {
  FakeRepo() : super(FakeDao());

  final List<Task> _tasks = [];

  @override
  Future<List<Task>> getTasks(String listId) async => _tasks;

  @override
  Future<void> addTask(Task task) async => _tasks.add(task);

  @override
  Future<void> deleteTask(String id) async =>
      _tasks.removeWhere((t) => t.id == id);

  @override
  Future<void> updateTask(Task task) async {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) _tasks[i] = task;
  }
}

/// ✅ Dummy DAO just to satisfy TaskRepository constructor
class FakeDao extends TaskDao {}

void main() {
  test('TaskNotifier adds task and updates state', () async {
    final container = ProviderContainer(
      overrides: [taskRepositoryProvider.overrideWithValue(FakeRepo())],
    );

    final notifier = container.read(taskProvider('L1').notifier);

    await notifier.addTask(Task.create(listId: 'L1', title: 'Notifier Test'));

    final state = container.read(taskProvider('L1')).value!;
    expect(state.length, 1);
    expect(state.first.title, 'Notifier Test');
  });
}
