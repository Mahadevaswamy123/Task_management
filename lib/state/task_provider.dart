import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dao/task_dao.dart';
import '../data/models/task.dart';
import '../data/repository/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(TaskDao());
});

final taskProvider =
    StateNotifierProvider.family<TaskNotifier, AsyncValue<List<Task>>, String>((
      ref,
      listId,
    ) {
      final repo = ref.watch(taskRepositoryProvider);
      return TaskNotifier(repo, listId)..loadTasks();
    });

/// ✅ GLOBAL SEARCH PROVIDER (NOT inside TaskNotifier)
final taskSearchProvider = FutureProvider.family<List<Task>, String>((
  ref,
  query,
) async {
  if (query.isEmpty) return [];
  final repo = ref.watch(taskRepositoryProvider);
  return await repo.search(query);
});

class TaskNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final TaskRepository _repo;
  final String listId;

  TaskNotifier(this._repo, this.listId) : super(const AsyncLoading());

  void sortTasks(String type) {
    state.whenData((tasks) {
      List<Task> sorted = [...tasks];

      switch (type) {
        case 'due_asc':
          sorted.sort(
            (a, b) => (a.dueDate ?? DateTime(9999)).compareTo(
              b.dueDate ?? DateTime(9999),
            ),
          );
          break;
        case 'due_desc':
          sorted.sort(
            (a, b) =>
                (b.dueDate ?? DateTime(0)).compareTo(a.dueDate ?? DateTime(0)),
          );
          break;
        case 'prio_high':
          sorted.sort((a, b) => b.priority.index.compareTo(a.priority.index));
          break;
        case 'prio_low':
          sorted.sort((a, b) => a.priority.index.compareTo(b.priority.index));
          break;
      }

      state = AsyncData(sorted);
    });
  }

  Future<void> loadTasks() async {
    try {
      final tasks = await _repo.getTasks(listId);
      state = AsyncData(tasks);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }

  Future<void> addTask(Task task) async {
    await _repo.addTask(task);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _repo.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _repo.deleteTask(id);
    await loadTasks();
  }

  Future<void> search(String query) async {
    final results = await _repo.search(query);
    state = AsyncData(results);
  }

  Future<void> filterByStatus(int statusIndex) async {
    final results = await _repo.filterStatus(listId, statusIndex);
    state = AsyncData(results);
  }
}
