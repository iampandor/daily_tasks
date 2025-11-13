import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import '../models/task.dart';

class DatabaseService {
  static const String _tasksBoxName = 'tasks';
  static const String _itemsBoxName = 'task_items';
  
  Box<Map>? _tasksBox;
  Box<Map>? _itemsBox;

  // Singleton pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Initialize Hive
  Future<void> connect() async {
    if (_tasksBox != null && _itemsBox != null) return;

    try {
      // Initialize Hive for Flutter (works on web, mobile, desktop)
      await Hive.initFlutter();
      
      // Open boxes
      _tasksBox = await Hive.openBox<Map>(_tasksBoxName);
      _itemsBox = await Hive.openBox<Map>(_itemsBoxName);
    } catch (e) {
      if (kDebugMode) {
        print('Database initialization error: $e');
      }
      rethrow;
    }
  }

  // Get all tasks with their items
  Future<List<Task>> getTasks() async {
    if (_tasksBox == null || _itemsBox == null) await connect();

    try {
      final tasks = <Task>[];
      
      // Get all tasks
      for (var key in _tasksBox!.keys) {
        final taskData = _tasksBox!.get(key) as Map;
        final taskId = taskData['id'] as String;
        final taskName = taskData['name'] as String;

        // Get items for this task
        final items = <TaskItem>[];
        for (var itemKey in _itemsBox!.keys) {
          final itemData = _itemsBox!.get(itemKey) as Map;
          if (itemData['task_id'] == taskId) {
            items.add(TaskItem(
              id: itemData['id'] as String,
              name: itemData['name'] as String,
              isCompleted: itemData['is_completed'] as bool,
            ));
          }
        }

        tasks.add(Task(
          id: taskId,
          name: taskName,
          items: items,
        ));
      }

      // Sort by creation order (reverse order since we want newest first)
      return tasks.reversed.toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading tasks: $e');
      }
      return [];
    }
  }

  // Add a new task
  Future<void> addTask(Task task) async {
    if (_tasksBox == null) await connect();

    try {
      await _tasksBox!.put(task.id, {
        'id': task.id,
        'name': task.name,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Add items if any
      for (final item in task.items) {
        await addTaskItem(task.id, item);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adding task: $e');
      }
      rethrow;
    }
  }

  // Update a task
  Future<void> updateTask(Task task) async {
    if (_tasksBox == null) await connect();

    try {
      final existingTask = _tasksBox!.get(task.id);
      if (existingTask != null) {
        await _tasksBox!.put(task.id, {
          'id': task.id,
          'name': task.name,
          'created_at': existingTask['created_at'],
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating task: $e');
      }
      rethrow;
    }
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    if (_tasksBox == null || _itemsBox == null) await connect();

    try {
      // Delete the task
      await _tasksBox!.delete(taskId);
      
      // Delete all items for this task
      final itemsToDelete = <dynamic>[];
      for (var key in _itemsBox!.keys) {
        final itemData = _itemsBox!.get(key) as Map;
        if (itemData['task_id'] == taskId) {
          itemsToDelete.add(key);
        }
      }
      
      for (var key in itemsToDelete) {
        await _itemsBox!.delete(key);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting task: $e');
      }
      rethrow;
    }
  }

  // Add a task item
  Future<void> addTaskItem(String taskId, TaskItem item) async {
    if (_itemsBox == null) await connect();

    try {
      await _itemsBox!.put(item.id, {
        'id': item.id,
        'task_id': taskId,
        'name': item.name,
        'is_completed': item.isCompleted,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error adding task item: $e');
      }
      rethrow;
    }
  }

  // Update a task item
  Future<void> updateTaskItem(String taskId, TaskItem item) async {
    if (_itemsBox == null) await connect();

    try {
      final existingItem = _itemsBox!.get(item.id);
      if (existingItem != null) {
        await _itemsBox!.put(item.id, {
          'id': item.id,
          'task_id': taskId,
          'name': item.name,
          'is_completed': item.isCompleted,
          'created_at': existingItem['created_at'],
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating task item: $e');
      }
      rethrow;
    }
  }

  // Delete a task item
  Future<void> deleteTaskItem(String taskId, String itemId) async {
    if (_itemsBox == null) await connect();

    try {
      await _itemsBox!.delete(itemId);
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting task item: $e');
      }
      rethrow;
    }
  }

  // Export tasks to JSON format for sharing
  Future<String> exportTasksToJson() async {
    if (_tasksBox == null || _itemsBox == null) await connect();

    try {
      final tasks = await getTasks();
      
      final exportData = {
        'version': '1.0',
        'exportDate': DateTime.now().toIso8601String(),
        'appName': 'Daily Tasks',
        'tasks': tasks.map((task) => {
          'id': task.id,
          'name': task.name,
          'items': task.items.map((item) => {
            'id': item.id,
            'name': item.name,
            'isCompleted': item.isCompleted,
          }).toList(),
        }).toList(),
      };
      
      return jsonEncode(exportData);
    } catch (e) {
      if (kDebugMode) {
        print('Error exporting tasks: $e');
      }
      rethrow;
    }
  }

  // Export tasks to text format (human-readable)
  Future<String> exportTasksToText() async {
    if (_tasksBox == null || _itemsBox == null) await connect();

    try {
      final tasks = await getTasks();
      final buffer = StringBuffer();
      
      buffer.writeln('=================================');
      buffer.writeln('EXPORTACIÓN DE LISTADOS DE HÁBITOS');
      buffer.writeln('=================================');
      buffer.writeln('Fecha: ${DateTime.now().toString().split('.')[0]}');
      buffer.writeln('Total de listados: ${tasks.length}');
      buffer.writeln('=================================\n');

      for (var i = 0; i < tasks.length; i++) {
        final task = tasks[i];
        final completedCount = task.items.where((item) => item.isCompleted).length;
        final totalCount = task.items.length;
        
        buffer.writeln('${i + 1}. ${task.name.toUpperCase()}');
        buffer.writeln('   Progreso: $completedCount/$totalCount (${task.progressPercentage.toStringAsFixed(0)}%)');
        buffer.writeln('   ---');
        
        if (task.items.isEmpty) {
          buffer.writeln('   (Sin hábitos)');
        } else {
          for (var j = 0; j < task.items.length; j++) {
            final item = task.items[j];
            final checkbox = item.isCompleted ? '[✓]' : '[ ]';
            buffer.writeln('   ${j + 1}. $checkbox ${item.name}');
          }
        }
        buffer.writeln('');
      }

      buffer.writeln('=================================');
      buffer.writeln('FIN DE LA EXPORTACIÓN');
      buffer.writeln('=================================');
      
      return buffer.toString();
    } catch (e) {
      if (kDebugMode) {
        print('Error exporting tasks: $e');
      }
      rethrow;
    }
  }

  // Import tasks from JSON file
  Future<List<Task>> importTasksFromJson(String jsonContent) async {
    if (_tasksBox == null || _itemsBox == null) await connect();

    try {
      final data = jsonDecode(jsonContent) as Map<String, dynamic>;
      
      // Validate format
      if (data['version'] == null || data['tasks'] == null) {
        throw Exception('Formato de archivo inválido');
      }

      final tasksList = data['tasks'] as List;
      final importedTasks = <Task>[];

      for (final taskData in tasksList) {
        final taskMap = taskData as Map<String, dynamic>;
        
        // Generate new IDs to avoid conflicts
        final newTaskId = DateTime.now().millisecondsSinceEpoch.toString() + 
                          '_${importedTasks.length}';
        
        final items = <TaskItem>[];
        if (taskMap['items'] != null) {
          final itemsList = taskMap['items'] as List;
          for (var i = 0; i < itemsList.length; i++) {
            final itemMap = itemsList[i] as Map<String, dynamic>;
            final newItemId = '${newTaskId}_item_$i';
            
            items.add(TaskItem(
              id: newItemId,
              name: itemMap['name'] as String,
              isCompleted: false, // Reset completion status on import
            ));
          }
        }

        final task = Task(
          id: newTaskId,
          name: taskMap['name'] as String,
          items: items,
        );

        importedTasks.add(task);
      }

      return importedTasks;
    } catch (e) {
      if (kDebugMode) {
        print('Error importing tasks: $e');
      }
      rethrow;
    }
  }

  // Close connection
  Future<void> close() async {
    // Hive boxes don't need to be closed in Flutter
    // They're managed automatically
  }
}
