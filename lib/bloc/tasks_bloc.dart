import 'package:flutter_bloc/flutter_bloc.dart';
import 'tasks_event.dart';
import 'tasks_state.dart';
import '../models/task.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  TasksBloc() : super(const TasksInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<AddTaskItem>(_onAddTaskItem);
    on<UpdateTaskItem>(_onUpdateTaskItem);
    on<DeleteTaskItem>(_onDeleteTaskItem);
    on<ToggleTaskItem>(_onToggleTaskItem);
  }

  void _onLoadTasks(LoadTasks event, Emitter<TasksState> emit) {
    emit(const TasksLoading());
    
    // Start with empty task list - users will add their own tasks
    final tasks = <Task>[];

    emit(TasksLoaded(tasks));
  }

  void _onAddTask(AddTask event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      final updatedTasks = List<Task>.from(currentState.tasks)..add(event.task);
      emit(TasksLoaded(updatedTasks));
    }
  }

  void _onUpdateTask(UpdateTask event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      final updatedTasks = currentState.tasks.map((task) {
        return task.id == event.task.id ? event.task : task;
      }).toList();
      emit(TasksLoaded(updatedTasks));
    }
  }

  void _onDeleteTask(DeleteTask event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      final updatedTasks = currentState.tasks
          .where((task) => task.id != event.taskId)
          .toList();
      emit(TasksLoaded(updatedTasks));
    }
  }

  void _onAddTaskItem(AddTaskItem event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      final updatedTasks = currentState.tasks.map((task) {
        if (task.id == event.taskId) {
          final updatedItems = List<TaskItem>.from(task.items)..add(event.item);
          return task.copyWith(items: updatedItems);
        }
        return task;
      }).toList();
      emit(TasksLoaded(updatedTasks));
    }
  }

  void _onUpdateTaskItem(UpdateTaskItem event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      final updatedTasks = currentState.tasks.map((task) {
        if (task.id == event.taskId) {
          final updatedItems = task.items.map((item) {
            return item.id == event.item.id ? event.item : item;
          }).toList();
          return task.copyWith(items: updatedItems);
        }
        return task;
      }).toList();
      emit(TasksLoaded(updatedTasks));
    }
  }

  void _onDeleteTaskItem(DeleteTaskItem event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      final updatedTasks = currentState.tasks.map((task) {
        if (task.id == event.taskId) {
          final updatedItems = task.items
              .where((item) => item.id != event.itemId)
              .toList();
          return task.copyWith(items: updatedItems);
        }
        return task;
      }).toList();
      emit(TasksLoaded(updatedTasks));
    }
  }

  void _onToggleTaskItem(ToggleTaskItem event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      final updatedTasks = currentState.tasks.map((task) {
        if (task.id == event.taskId) {
          final updatedItems = task.items.map((item) {
            if (item.id == event.itemId) {
              return item.copyWith(isCompleted: !item.isCompleted);
            }
            return item;
          }).toList();
          return task.copyWith(items: updatedItems);
        }
        return task;
      }).toList();
      emit(TasksLoaded(updatedTasks));
    }
  }
}
