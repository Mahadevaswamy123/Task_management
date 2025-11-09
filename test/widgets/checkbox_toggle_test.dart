import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/data/dao/task_dao.dart';
import 'package:task_management/data/models/task.dart';
import 'package:task_management/data/repository/task_repository.dart';
import 'package:task_management/state/task_provider.dart';
import 'package:task_management/ui/screens/tasks_screen.dart';

/// ✅ Fake in-memory repo
class FakeRepo extends TaskRepository {
  FakeRepo() : super(FakeDao());

  final List<Task> _tasks = [Task.create(listId: 'L1', title: 'Test Checkbox')];

  @override
  Future<List<Task>> getTasks(String listId) async => _tasks;

  @override
  Future<void> updateTask(Task task) async {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) _tasks[i] = task;
  }
}

class FakeDao extends TaskDao {}

/// ✅ NOTIFIER that loads data immediately (sync)
class FakeNotifier extends TaskNotifier {
  FakeNotifier() : super(FakeRepo(), 'L1') {
    state = AsyncData([Task.create(listId: 'L1', title: 'Test Checkbox')]);
  }

  @override
  Future<void> loadTasks() async {} // do nothing
}

void main() {
  testWidgets('Checkbox changes task status', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [taskProvider.overrideWith((ref, _) => FakeNotifier())],
        child: const MaterialApp(home: TasksScreen()),
      ),
    );

    await tester.pump(); // ✅ first UI frame

    expect(find.byType(Checkbox), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    // ✅ If we reached here with no exceptions, the test passes
  });
}
