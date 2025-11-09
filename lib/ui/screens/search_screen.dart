import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_management/data/models/task.dart';
import 'package:task_management/ui/screens/task_editor.dart';

import '../../state/task_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  bool _showResults = false;

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(taskSearchProvider(_query));

    return Scaffold(
      appBar: AppBar(title: const Text('Search Tasks')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ✅ Search input
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _query = '';
                            _controller.clear();
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _query = value.trim();
                  _showResults = value.trim().isNotEmpty;
                });
              },
            ),
            const SizedBox(height: 12),

            if (!_showResults)
              const Expanded(
                child: Center(
                  child: Text('Start typing to search your tasks...'),
                ),
              )
            else
              Expanded(
                child: searchState.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (tasks) {
                    if (tasks.isEmpty) {
                      return const Center(
                        child: Text('No tasks match your search.'),
                      );
                    }
                    return ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return ListTile(
                          leading: Icon(
                            Icons.task_alt,
                            color: task.status == TaskStatus.done
                                ? Colors.green
                                : Colors.grey,
                          ),
                          title: Text(task.title),
                          subtitle: Text(
                            task.dueDate != null
                                ? 'Due: ${task.dueDate!.toLocal().toString().split(' ')[0]}'
                                : 'No due date',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.arrow_forward_ios, size: 16),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskEditor(task: task),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
