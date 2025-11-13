import 'package:equatable/equatable.dart';
import '../models/task.dart';

abstract class TasksState extends Equatable {
  const TasksState();

  @override
  List<Object?> get props => [];
}

class TasksInitial extends TasksState {
  const TasksInitial();
}

class TasksLoading extends TasksState {
  const TasksLoading();
}

class TasksLoaded extends TasksState {
  final List<Task> tasks;

  const TasksLoaded(this.tasks);

  @override
  List<Object?> get props => [tasks];

  TasksLoaded copyWith({
    List<Task>? tasks,
  }) {
    return TasksLoaded(tasks ?? this.tasks);
  }
}

class TasksError extends TasksState {
  final String message;

  const TasksError(this.message);

  @override
  List<Object?> get props => [message];
}

class TasksExported extends TasksState {
  final List<Task> tasks;
  final String exportText;

  const TasksExported(this.tasks, this.exportText);

  @override
  List<Object?> get props => [tasks, exportText];
}
