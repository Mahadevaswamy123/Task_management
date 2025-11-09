import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_management/data/models/task.dart';
import 'package:task_management/state/task_provider.dart';
import 'package:task_management/ui/screens/task_editor.dart';
import 'package:task_management/ui/widgets/task_card.dart';

import '../../state/theme_provider.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listId =
        (ModalRoute.of(context)?.settings.arguments ?? 'test-list') as String;
    final tasksState = ref.watch(taskProvider(listId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        centerTitle: true,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(
              ref.watch(themeProvider) ? Icons.dark_mode : Icons.light_mode,
            ),
            onPressed: () {
              ref.read(themeProvider.notifier).state = !ref.read(themeProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.search_outlined),
            onPressed: () {
              // optional: implement search screen later
            },
          ),
          PopupMenuButton(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              ref.read(taskProvider(listId).notifier).sortTasks(value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'due_asc', child: Text('Due Date ↑')),
              PopupMenuItem(value: 'due_desc', child: Text('Due Date ↓')),
              PopupMenuItem(
                value: 'prio_high',
                child: Text('Priority High → Low'),
              ),
              PopupMenuItem(
                value: 'prio_low',
                child: Text('Priority Low → High'),
              ),
            ],
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 8),
          _StatusFilterChips(listId: listId),
          const SizedBox(height: 8),

          Expanded(
            child: tasksState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const Center(
                    child: Text(
                      'No tasks yet.\nTap + to add one!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }

                // ✅ DUE SOON SECTION
                final dueSoon = tasks.where((t) {
                  return t.dueDate != null &&
                      t.dueDate!.isAfter(DateTime.now()) &&
                      t.dueDate!.isBefore(
                        DateTime.now().add(const Duration(hours: 48)),
                      );
                }).toList();

                return ListView(
                  padding: const EdgeInsets.only(bottom: 100),
                  children: [
                    if (dueSoon.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Text(
                          'Due Soon',
                          style: Theme.of(context).textTheme.titleMedium!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      ...dueSoon.map(
                        (task) => TaskCard(
                          task: task,
                          onToggle: () {
                            final nextStatus =
                                TaskStatus.values[(task.status.index + 1) %
                                    TaskStatus.values.length];
                            ref
                                .read(taskProvider(listId).notifier)
                                .updateTask(task.copyWith(status: nextStatus));
                          },
                          onDelete: () {
                            ref
                                .read(taskProvider(listId).notifier)
                                .deleteTask(task.id);
                          },
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => DraggableScrollableSheet(
                                expand: false,
                                initialChildSize: 0.85,
                                minChildSize: 0.5,
                                maxChildSize: 0.95,
                                builder: (context, scrollController) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                    ),
                                    child: TaskEditor(
                                      task: task, // or listId: listId for new
                                      scrollController: scrollController,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(thickness: 0.5),
                    ],

                    // ✅ MAIN TASK LIST
                    ...tasks.map(
                      (task) => Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          color: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          ref
                              .read(taskProvider(listId).notifier)
                              .deleteTask(task.id);
                        },
                        child: TaskCard(
                          task: task,
                          onToggle: () {
                            final nextStatus =
                                TaskStatus.values[(task.status.index + 1) %
                                    TaskStatus.values.length];
                            ref
                                .read(taskProvider(listId).notifier)
                                .updateTask(task.copyWith(status: nextStatus));
                          },
                          onDelete: () {
                            ref
                                .read(taskProvider(listId).notifier)
                                .deleteTask(task.id);
                          },
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => DraggableScrollableSheet(
                                expand: false,
                                initialChildSize: 0.85,
                                minChildSize: 0.5,
                                maxChildSize: 0.95,
                                builder: (context, scrollController) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                    ),
                                    child: TaskEditor(
                                      task: task, // or listId: listId for new
                                      scrollController: scrollController,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: TaskEditor(
                  listId: listId,
                  scrollController: scrollController,
                ),
              );
            },
          ),
        ),
        label: const Text('Add Task'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class _StatusFilterChips extends ConsumerStatefulWidget {
  final String listId;
  const _StatusFilterChips({required this.listId});

  @override
  ConsumerState<_StatusFilterChips> createState() => _StatusFilterChipsState();
}

class _StatusFilterChipsState extends ConsumerState<_StatusFilterChips> {
  int _selected = -1; // -1 = All

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text("All"),
          selectedColor: colorScheme.primaryContainer,
          selected: _selected == -1,
          onSelected: (_) {
            setState(() => _selected = -1);
            // ref.read(taskProvider(widget.listId).notifier).loadTasks();
          },
        ),
        ChoiceChip(
          label: const Text("Todo"),
          selectedColor: colorScheme.primaryContainer,
          selected: _selected == 0,
          onSelected: (_) {
            setState(() => _selected = 0);
            ref.read(taskProvider(widget.listId).notifier).filterByStatus(0);
          },
        ),
        ChoiceChip(
          label: const Text("In-Progress"),
          selectedColor: colorScheme.primaryContainer,
          selected: _selected == 1,
          onSelected: (_) {
            setState(() => _selected = 1);
            ref.read(taskProvider(widget.listId).notifier).filterByStatus(1);
          },
        ),
        ChoiceChip(
          label: const Text("Done"),
          selectedColor: colorScheme.primaryContainer,
          selected: _selected == 2,
          onSelected: (_) {
            setState(() => _selected = 2);
            ref.read(taskProvider(widget.listId).notifier).filterByStatus(2);
          },
        ),
      ],
    );
  }
}
