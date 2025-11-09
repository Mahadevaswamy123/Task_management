import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'task_provider.dart';

/// A model representing summary numbers for a list
class TaskSummary {
  final int total;
  final int done;

  TaskSummary({required this.total, required this.done});
}

/// Provider (family) that returns summary for a given listId
final taskSummaryProvider = FutureProvider.family<TaskSummary, String>((
  ref,
  listId,
) async {
  final repo = ref.watch(taskRepositoryProvider);

  // Recompute summary when tasks change
  ref.watch(taskProvider(listId));

  final tasks = await repo.getTasks(listId);
  final doneCount = tasks.where((t) => t.status.index == 2).length;

  return TaskSummary(total: tasks.length, done: doneCount);
});
