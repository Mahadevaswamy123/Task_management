import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dao/task_list_dao.dart';
import '../data/models/task_list.dart';
import '../data/repository/task_list_repository.dart';

/// Repository provider
final taskListRepositoryProvider = Provider<TaskListRepository>((ref) {
  return TaskListRepository(TaskListDao());
});

/// Main provider used by UI
final taskListsProvider =
    StateNotifierProvider<TaskListNotifier, AsyncValue<List<TaskList>>>((ref) {
      final repo = ref.watch(taskListRepositoryProvider);
      return TaskListNotifier(repo)..loadLists();
    });

class TaskListNotifier extends StateNotifier<AsyncValue<List<TaskList>>> {
  final TaskListRepository _repo;

  TaskListNotifier(this._repo) : super(const AsyncLoading());

  Future<void> loadLists() async {
    try {
      final lists = await _repo.getLists();
      state = AsyncData(lists);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> addList(String name) async {
    await _repo.addList(name);
    await loadLists();
  }

  Future<void> renameList(String id, String newName) async {
    await _repo.renameList(id, newName);
    await loadLists();
  }

  Future<void> deleteList(String id) async {
    await _repo.deleteList(id);
    await loadLists();
  }
}
