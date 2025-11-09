import 'package:flutter/material.dart';

class ListCard extends StatelessWidget {
  final String title;
  final int totalTasks;
  final int completedTasks;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onRename;

  const ListCard({
    super.key,
    required this.title,
    required this.totalTasks,
    required this.completedTasks,
    required this.onTap,
    this.onDelete,
    this.onRename,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalTasks == 0
        ? 0.0
        : (completedTasks / totalTasks).clamp(0.0, 1.0);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        onLongPress: onRename, // rename when long-pressed
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // ✅ Circle progress indicator (Material 3 style)
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 40,
                    width: 40,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 4,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),

              const SizedBox(width: 16),

              // ✅ Text section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '$totalTasks tasks • $completedTasks done',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              // ✅ More menu
              PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                itemBuilder: (context) => [
                  if (onRename != null)
                    const PopupMenuItem(value: 'rename', child: Text('Rename')),
                  if (onDelete != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                ],
                onSelected: (value) {
                  if (value == 'rename' && onRename != null) onRename!();
                  if (value == 'delete' && onDelete != null) onDelete!();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
