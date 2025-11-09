import 'package:uuid/uuid.dart';

class TaskList {
  final String id;
  final String name;
  final DateTime createdAt;

  TaskList({required this.id, required this.name, required this.createdAt});

  // Create new list with random id
  factory TaskList.create(String name) {
    return TaskList(
      id: const Uuid().v4(),
      name: name,
      createdAt: DateTime.now(),
    );
  }

  // Convert to DB map
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'created_at': createdAt.toIso8601String()};
  }

  // Convert DB row to model
  factory TaskList.fromMap(Map<String, dynamic> map) {
    return TaskList(
      id: map['id'],
      name: map['name'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
  TaskList copyWith({String? id, String? name, DateTime? createdAt}) {
    return TaskList(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
