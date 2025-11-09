import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/task.dart';
import '../../state/task_provider.dart';

class TaskEditor extends ConsumerStatefulWidget {
  final Task? task;
  final String? listId;
  final ScrollController?
  scrollController; // provided by DraggableScrollableSheet

  const TaskEditor({super.key, this.task, this.listId, this.scrollController})
    : assert(
        task != null || listId != null,
        'Either task or listId must be provided',
      );

  @override
  ConsumerState<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends ConsumerState<TaskEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  DateTime? _dueDate;
  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.todo;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _dueDate = t?.dueDate;
    _priority = t?.priority ?? TaskPriority.medium;
    _status = t?.status ?? TaskStatus.todo;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => DateFormat.yMMMd().format(d);

  Color _priorityColor(BuildContext ctx) {
    switch (_priority) {
      case TaskPriority.high:
        return Theme.of(ctx).colorScheme.error;
      case TaskPriority.medium:
        return Theme.of(ctx).colorScheme.primary;
      case TaskPriority.low:
        return Theme.of(ctx).colorScheme.tertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;
    final effectiveListId = widget.task?.listId ?? widget.listId!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final content = Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: bottomInset + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grabber
          Center(
            child: Container(
              width: 48,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          Text(
            isEditing ? 'Edit task' : 'New task',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          Form(
            key: _formKey,
            child: Column(
              children: [
                // Title
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    hintText: 'What do you want to do?',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Title required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Description
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Notes (optional)',
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 12),

                // Due date row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dueDate == null
                            ? 'No due date'
                            : _formatDate(_dueDate!),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(_dueDate == null ? 'Set date' : 'Change'),
                    ),
                    if (_dueDate != null)
                      IconButton(
                        tooltip: 'Clear date',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _dueDate = null),
                      ),
                  ],
                ),

                const SizedBox(height: 8),

                // Priority chips
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    children: TaskPriority.values.map((p) {
                      final selected = p == _priority;
                      Color dotColor;
                      switch (p) {
                        case TaskPriority.high:
                          dotColor = Theme.of(context).colorScheme.error;
                          break;
                        case TaskPriority.medium:
                          dotColor = Theme.of(context).colorScheme.primary;
                          break;
                        case TaskPriority.low:
                          dotColor = Theme.of(context).colorScheme.tertiary;
                          break;
                      }
                      return ChoiceChip(
                        label: Text(p.name.toUpperCase()),
                        selected: selected,
                        onSelected: (_) => setState(() => _priority = p),
                        avatar: CircleAvatar(
                          radius: 6,
                          backgroundColor: dotColor,
                        ),
                        selectedColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Status (only visible while editing)
                if (isEditing) ...[
                  Row(
                    children: [
                      const Text('Status:'),
                      const SizedBox(width: 12),
                      DropdownButton<TaskStatus>(
                        value: _status,
                        items: TaskStatus.values
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.name.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _status = v!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _save(context, effectiveListId, isEditing),
                    child: Text(isEditing ? 'Save changes' : 'Create task'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // If a ScrollController is provided (from DraggableScrollableSheet), use it;
    // otherwise wrap in SingleChildScrollView to allow keyboard scrolling.
    final child = widget.scrollController != null
        ? ListView(
            controller: widget.scrollController,
            padding: EdgeInsets.zero,
            children: [content],
          )
        : SingleChildScrollView(child: content);

    // Constrain height for full-screen feel, allow sheet to expand
    return SafeArea(
      top: false,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        child: child,
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save(
    BuildContext context,
    String listId,
    bool isEditing,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    final repoNotifier = ref.read(taskProvider(listId).notifier);

    if (!isEditing) {
      final newTask = Task.create(
        listId: listId,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
        dueDate: _dueDate,
        priority: _priority,
      );
      await repoNotifier.addTask(newTask);
    } else {
      final updated = widget.task!.copyWith(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        dueDate: _dueDate,
        priority: _priority,
        status: _status,
      );
      await repoNotifier.updateTask(updated);
    }

    if (Navigator.canPop(context)) Navigator.pop(context);
  }
}
