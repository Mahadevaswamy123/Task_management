import '../dao/task_dao.dart';
import '../models/task.dart';

class TaskRepository {
  final TaskDao _dao;

  TaskRepository(this._dao);

  Future<List<Task>> getTasks(String listId) async {
    try {
      return await _dao.getTasksByList(listId);
    } catch (e) {
      throw Exception("Failed to load tasks: $e");
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await _dao.insertTask(task);
    } catch (e) {
      throw Exception("Failed to add task: $e");
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _dao.updateTask(task);
    } catch (e) {
      throw Exception("Failed to update task: $e");
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _dao.deleteTask(id);
    } catch (e) {
      throw Exception("Failed to delete task: $e");
    }
  }

  Future<List<Task>> search(String query) async {
    try {
      return await _dao.search(query);
    } catch (e) {
      throw Exception("Search failed: $e");
    }
  }

  Future<List<Task>> filterStatus(String listId, int statusIndex) async {
    try {
      return await _dao.filterByStatus(listId, statusIndex);
    } catch (e) {
      throw Exception("Filter failed: $e");
    }
  }
}
