import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final String id;
  final String name;
  final List<TaskItem> items;

  const Task({
    required this.id,
    required this.name,
    required this.items,
  });

  Task copyWith({
    String? id,
    String? name,
    List<TaskItem>? items,
  }) {
    return Task(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
    );
  }

  int get completedCount => items.where((item) => item.isCompleted).length;
  int get totalCount => items.length;
  String get progressFraction => '$completedCount/$totalCount';
  double get progressPercentage => totalCount > 0 ? completedCount / totalCount : 0.0;

  @override
  List<Object?> get props => [id, name, items];
}

class TaskItem extends Equatable {
  final String id;
  final String name;
  final bool isCompleted;

  const TaskItem({
    required this.id,
    required this.name,
    required this.isCompleted,
  });

  TaskItem copyWith({
    String? id,
    String? name,
    bool? isCompleted,
  }) {
    return TaskItem(
      id: id ?? this.id,
      name: name ?? this.name,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [id, name, isCompleted];
}
