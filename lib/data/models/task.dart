import 'package:uuid/uuid.dart';

enum TaskStatus { todo, inProgress, done }

enum TaskPriority { low, medium, high }

class Task {
  final String id;
  final String listId;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final List<String> tags;

  Task({
    required this.id,
    required this.listId,
    required this.title,
    this.description,
    this.dueDate,
    required this.priority,
    required this.status,
    this.tags = const [],
  });

  // Create new task with defaults
  factory Task.create({
    required String listId,
    required String title,
    String? description,
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
  }) {
    return Task(
      id: const Uuid().v4(),
      listId: listId,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      status: TaskStatus.todo,
      tags: [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'list_id': listId,
      'title': title,
      'description': description,
      'due_date': dueDate?.toIso8601String(),
      'priority': priority.index,
      'status': status.index,
      'tags': tags.join(','), // stored as CSV
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      listId: map['list_id'],
      title: map['title'],
      description: map['description'],
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date']) : null,
      priority: TaskPriority.values[map['priority']],
      status: TaskStatus.values[map['status']],
      tags: map['tags']?.split(',') ?? [],
    );
  }
  Task copyWith({
    String? id,
    String? listId,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    List<String>? tags,
  }) {
    return Task(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      tags: tags ?? this.tags,
    );
  }
}
