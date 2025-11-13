import 'package:flutter_bloc/flutter_bloc.dart';
import 'tasks_event.dart';
import 'tasks_state.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final DatabaseService _databaseService = DatabaseService();

  TasksBloc() : super(const TasksInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<AddTaskItem>(_onAddTaskItem);
    on<UpdateTaskItem>(_onUpdateTaskItem);
    on<DeleteTaskItem>(_onDeleteTaskItem);
    on<ToggleTaskItem>(_onToggleTaskItem);
    on<ExportTasks>(_onExportTasks);
    on<ImportTasks>(_onImportTasks);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TasksState> emit) async {
    emit(const TasksLoading());
    
    try {
      // Load tasks from database
      final tasks = await _databaseService.getTasks();
      emit(TasksLoaded(tasks));
    } catch (e) {
      emit(TasksError('Failed to load tasks: $e'));
    }
  }

  Future<void> _onAddTask(AddTask event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      try {
        // Save to database
        await _databaseService.addTask(event.task);
        
        // Update UI state
        final currentState = state as TasksLoaded;
        final updatedTasks = List<Task>.from(currentState.tasks)..add(event.task);
        emit(TasksLoaded(updatedTasks));
      } catch (e) {
        emit(TasksError('Failed to add task: $e'));
        // Restore previous state
        emit(state);
      }
    }
  }

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      
      try {
        // Save to database
        await _databaseService.updateTask(event.task);
        
        // Update UI state
        final updatedTasks = currentState.tasks.map((task) {
          return task.id == event.task.id ? event.task : task;
        }).toList();
        emit(TasksLoaded(updatedTasks));
      } catch (e) {
        emit(TasksError('Failed to update task: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      
      try {
        // Delete from database
        await _databaseService.deleteTask(event.taskId);
        
        // Update UI state
        final updatedTasks = currentState.tasks
            .where((task) => task.id != event.taskId)
            .toList();
        emit(TasksLoaded(updatedTasks));
      } catch (e) {
        emit(TasksError('Failed to delete task: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  Future<void> _onAddTaskItem(AddTaskItem event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      
      try {
        // Save to database
        await _databaseService.addTaskItem(event.taskId, event.item);
        
        // Update UI state
        final updatedTasks = currentState.tasks.map((task) {
          if (task.id == event.taskId) {
            final updatedItems = List<TaskItem>.from(task.items)..add(event.item);
            return task.copyWith(items: updatedItems);
          }
          return task;
        }).toList();
        emit(TasksLoaded(updatedTasks));
      } catch (e) {
        emit(TasksError('Failed to add item: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  Future<void> _onUpdateTaskItem(UpdateTaskItem event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      
      try {
        // Save to database
        await _databaseService.updateTaskItem(event.taskId, event.item);
        
        // Update UI state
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
      } catch (e) {
        emit(TasksError('Failed to update item: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  Future<void> _onDeleteTaskItem(DeleteTaskItem event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      
      try {
        // Delete from database
        await _databaseService.deleteTaskItem(event.taskId, event.itemId);
        
        // Update UI state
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
      } catch (e) {
        emit(TasksError('Failed to delete item: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  Future<void> _onToggleTaskItem(ToggleTaskItem event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      
      try {
        // Find the item and toggle it
        TaskItem? toggledItem;
        final updatedTasks = currentState.tasks.map((task) {
          if (task.id == event.taskId) {
            final updatedItems = task.items.map((item) {
              if (item.id == event.itemId) {
                toggledItem = item.copyWith(isCompleted: !item.isCompleted);
                return toggledItem!;
              }
              return item;
            }).toList();
            return task.copyWith(items: updatedItems);
          }
          return task;
        }).toList();
        
        // Save to database if item was found
        if (toggledItem != null) {
          await _databaseService.updateTaskItem(event.taskId, toggledItem!);
        }
        
        // Update UI state
        emit(TasksLoaded(updatedTasks));
      } catch (e) {
        emit(TasksError('Failed to toggle item: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  Future<void> _onExportTasks(ExportTasks event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      
      try {
        // Get the formatted JSON
        final exportJson = await _databaseService.exportTasksToJson();
        
        // Emit a special state that includes the export text
        emit(TasksExported(currentState.tasks, exportJson));
        
        // Return to normal loaded state
        emit(currentState);
      } catch (e) {
        emit(TasksError('Failed to export tasks: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  Future<void> _onImportTasks(ImportTasks event, Emitter<TasksState> emit) async {
    if (state is TasksLoaded) {
      final currentState = state as TasksLoaded;
      emit(const TasksLoading());
      
      try {
        // Import tasks from JSON
        final importedTasks = await _databaseService.importTasksFromJson(event.jsonContent);
        
        // Add each imported task to the database
        for (final task in importedTasks) {
          await _databaseService.addTask(task);
        }
        
        // Reload all tasks
        final allTasks = await _databaseService.getTasks();
        emit(TasksLoaded(allTasks));
      } catch (e) {
        emit(TasksError('Failed to import tasks: $e'));
        // Restore previous state
        emit(currentState);
      }
    }
  }

  @override
  Future<void> close() {
    _databaseService.close();
    return super.close();
  }
}
