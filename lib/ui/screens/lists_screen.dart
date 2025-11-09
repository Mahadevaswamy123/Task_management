import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/task_list_provider.dart';
import '../../state/task_summary_provider.dart';
import '../../state/theme_provider.dart';
import '../widgets/list_card.dart';
import 'list_editor.dart';

class ListsScreen extends ConsumerWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsState = ref.watch(taskListsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Lists'),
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
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
        ],
      ),

      body: listsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (lists) {
          if (lists.isEmpty) {
            return const Center(
              child: Text(
                'No lists yet.\nTap + to create one!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: lists.length,
            itemBuilder: (context, index) {
              final list = lists[index];

              return Dismissible(
                key: ValueKey(list.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  ref.read(taskListsProvider.notifier).deleteList(list.id);
                },
                child: Consumer(
                  builder: (context, ref, _) {
                    final summary = ref.watch(taskSummaryProvider(list.id));

                    return summary.when(
                      loading: () => ListCard(
                        title: list.name,
                        totalTasks: 0,
                        completedTasks: 0,
                        onTap: () {},
                      ),
                      error: (_, __) => ListCard(
                        title: list.name,
                        totalTasks: 0,
                        completedTasks: 0,
                        onTap: () {},
                      ),
                      data: (s) => ListCard(
                        title: list.name,
                        totalTasks: s.total,
                        completedTasks: s.done,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/tasks',
                            arguments: list.id,
                          );
                        },
                        onRename: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => ListEditor(
                              listId: list.id,
                              initialName: list.name,
                            ),
                          );
                        },
                        onDelete: () {
                          ref
                              .read(taskListsProvider.notifier)
                              .deleteList(list.id);
                        },
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const ListEditor(),
          );
        },
        label: const Text('New List'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
