import 'package:postgres/postgres.dart';
import '../models/task.dart';

class DatabaseService {
  Connection? _connection;
  
  // Database configuration
  static const String host = 'localhost';
  static const int port = 5432;
  static const String database = 'daily_tasks';
  static const String username = 'postgres';
  static const String password = 'postgres';

  // Singleton pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Connect to database
  Future<void> connect() async {
    if (_connection != null) return;

    try {
      _connection = await Connection.open(
        Endpoint(
          host: host,
          port: port,
          database: database,
          username: username,
          password: password,
        ),
        settings: const ConnectionSettings(sslMode: SslMode.disable),
      );
      
      await _initializeTables();
    } catch (e) {
      print('Database connection error: $e');
      rethrow;
    }
  }

  // Initialize database tables
  Future<void> _initializeTables() async {
    if (_connection == null) return;

    // Create tasks table
    await _connection!.execute('''
      CREATE TABLE IF NOT EXISTS tasks (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create task_items table
    await _connection!.execute('''
      CREATE TABLE IF NOT EXISTS task_items (
        id TEXT PRIMARY KEY,
        task_id TEXT NOT NULL,
        name TEXT NOT NULL,
        is_completed BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');
  }

  // Get all tasks with their items
  Future<List<Task>> getTasks() async {
    if (_connection == null) await connect();

    try {
      // Get all tasks
      final tasksResult = await _connection!.execute(
        'SELECT id, name FROM tasks ORDER BY created_at DESC'
      );

      final tasks = <Task>[];
      
      for (final row in tasksResult) {
        final taskId = row[0] as String;
        final taskName = row[1] as String;

        // Get items for this task
        final itemsResult = await _connection!.execute(
          'SELECT id, name, is_completed FROM task_items WHERE task_id = @taskId ORDER BY created_at',
          parameters: {'taskId': taskId},
        );

        final items = itemsResult.map((itemRow) {
          return TaskItem(
            id: itemRow[0] as String,
            name: itemRow[1] as String,
            isCompleted: itemRow[2] as bool,
          );
        }).toList();

        tasks.add(Task(
          id: taskId,
          name: taskName,
          items: items,
        ));
      }

      return tasks;
    } catch (e) {
      print('Error loading tasks: $e');
      return [];
    }
  }

  // Add a new task
  Future<void> addTask(Task task) async {
    if (_connection == null) await connect();

    try {
      await _connection!.execute(
        'INSERT INTO tasks (id, name) VALUES (@id, @name)',
        parameters: {'id': task.id, 'name': task.name},
      );

      // Add items if any
      for (final item in task.items) {
        await addTaskItem(task.id, item);
      }
    } catch (e) {
      print('Error adding task: $e');
      rethrow;
    }
  }

  // Update a task
  Future<void> updateTask(Task task) async {
    if (_connection == null) await connect();

    try {
      await _connection!.execute(
        'UPDATE tasks SET name = @name WHERE id = @id',
        parameters: {'id': task.id, 'name': task.name},
      );
    } catch (e) {
      print('Error updating task: $e');
      rethrow;
    }
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    if (_connection == null) await connect();

    try {
      // Items will be deleted automatically due to CASCADE
      await _connection!.execute(
        'DELETE FROM tasks WHERE id = @id',
        parameters: {'id': taskId},
      );
    } catch (e) {
      print('Error deleting task: $e');
      rethrow;
    }
  }

  // Add a task item
  Future<void> addTaskItem(String taskId, TaskItem item) async {
    if (_connection == null) await connect();

    try {
      await _connection!.execute(
        'INSERT INTO task_items (id, task_id, name, is_completed) VALUES (@id, @taskId, @name, @isCompleted)',
        parameters: {
          'id': item.id,
          'taskId': taskId,
          'name': item.name,
          'isCompleted': item.isCompleted,
        },
      );
    } catch (e) {
      print('Error adding task item: $e');
      rethrow;
    }
  }

  // Update a task item
  Future<void> updateTaskItem(String taskId, TaskItem item) async {
    if (_connection == null) await connect();

    try {
      await _connection!.execute(
        'UPDATE task_items SET name = @name, is_completed = @isCompleted WHERE id = @id AND task_id = @taskId',
        parameters: {
          'id': item.id,
          'taskId': taskId,
          'name': item.name,
          'isCompleted': item.isCompleted,
        },
      );
    } catch (e) {
      print('Error updating task item: $e');
      rethrow;
    }
  }

  // Delete a task item
  Future<void> deleteTaskItem(String taskId, String itemId) async {
    if (_connection == null) await connect();

    try {
      await _connection!.execute(
        'DELETE FROM task_items WHERE id = @id AND task_id = @taskId',
        parameters: {'id': itemId, 'taskId': taskId},
      );
    } catch (e) {
      print('Error deleting task item: $e');
      rethrow;
    }
  }

  // Close connection
  Future<void> close() async {
    await _connection?.close();
    _connection = null;
  }
}
