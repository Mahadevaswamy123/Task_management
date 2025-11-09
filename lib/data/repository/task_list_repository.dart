import '../dao/task_list_dao.dart';
import '../models/task_list.dart';

class TaskListRepository {
  final TaskListDao _dao;

  TaskListRepository(this._dao);

  Future<List<TaskList>> getLists() async {
    try {
      return await _dao.getLists();
    } catch (e) {
      throw Exception("Failed to load lists: $e");
    }
  }

  Future<void> addList(String name) async {
    try {
      final list = TaskList.create(name);
      await _dao.insertList(list);
    } catch (e) {
      throw Exception("Failed to create list: $e");
    }
  }

  /// ✅ Updated: accepts id + newName instead of whole object
  Future<void> renameList(String id, String newName) async {
    try {
      await _dao.updateListName(id, newName);
    } catch (e) {
      throw Exception("Failed to rename list: $e");
    }
  }

  Future<void> deleteList(String id) async {
    try {
      await _dao.deleteList(id);
    } catch (e) {
      throw Exception("Failed to delete list: $e");
    }
  }
}
