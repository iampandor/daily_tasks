import 'package:equatable/equatable.dart';
import '../models/task.dart';

abstract class TasksEvent extends Equatable {
  const TasksEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasks extends TasksEvent {
  const LoadTasks();
}

class AddTask extends TasksEvent {
  final Task task;

  const AddTask(this.task);

  @override
  List<Object?> get props => [task];
}

class UpdateTask extends TasksEvent {
  final Task task;

  const UpdateTask(this.task);

  @override
  List<Object?> get props => [task];
}

class DeleteTask extends TasksEvent {
  final String taskId;

  const DeleteTask(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class AddTaskItem extends TasksEvent {
  final String taskId;
  final TaskItem item;

  const AddTaskItem(this.taskId, this.item);

  @override
  List<Object?> get props => [taskId, item];
}

class UpdateTaskItem extends TasksEvent {
  final String taskId;
  final TaskItem item;

  const UpdateTaskItem(this.taskId, this.item);

  @override
  List<Object?> get props => [taskId, item];
}

class DeleteTaskItem extends TasksEvent {
  final String taskId;
  final String itemId;

  const DeleteTaskItem(this.taskId, this.itemId);

  @override
  List<Object?> get props => [taskId, itemId];
}

class ToggleTaskItem extends TasksEvent {
  final String taskId;
  final String itemId;

  const ToggleTaskItem(this.taskId, this.itemId);

  @override
  List<Object?> get props => [taskId, itemId];
}

class ExportTasks extends TasksEvent {
  const ExportTasks();
}

class ImportTasks extends TasksEvent {
  final String jsonContent;

  const ImportTasks(this.jsonContent);

  @override
  List<Object?> get props => [jsonContent];
}
