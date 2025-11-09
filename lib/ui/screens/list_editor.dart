import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/task_list_provider.dart';

/// Full-screen-ish bottom sheet to Create/Rename a list
class ListEditor extends ConsumerStatefulWidget {
  final String? listId; // if provided -> rename mode
  final String? initialName; // prefill when renaming

  const ListEditor({super.key, this.listId, this.initialName});

  @override
  ConsumerState<ListEditor> createState() => _ListEditorState();
}

class _ListEditorState extends ConsumerState<ListEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;

  bool get _isEditing => widget.listId != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: bottomInset + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // grabber
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              Text(
                _isEditing ? 'Rename list' : 'New list',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _nameCtrl,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'List name *',
                    hintText: 'e.g. Personal, Work, Shopping',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Name required';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _save(),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(_isEditing ? 'Save' : 'Create'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameCtrl.text.trim();
    final notifier = ref.read(taskListsProvider.notifier);

    if (_isEditing) {
      await notifier.renameList(widget.listId!, name);
    } else {
      await notifier.addList(name);
    }

    if (mounted && Navigator.canPop(context)) Navigator.pop(context);
  }
}
