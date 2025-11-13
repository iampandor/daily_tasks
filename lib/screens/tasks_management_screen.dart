import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../bloc/tasks_bloc.dart';
import '../bloc/tasks_event.dart';
import '../bloc/tasks_state.dart';
import '../models/task.dart';
import 'task_details_screen.dart';

class TasksManagementScreen extends StatelessWidget {
  const TasksManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TasksBloc()..add(const LoadTasks()),
      child: const _TasksManagementView(),
    );
  }
}

class _TasksManagementView extends StatelessWidget {
  const _TasksManagementView();

  // Get color based on progress (red to green)
  Color _getProgressColor(double progress) {
    if (progress == 0.0) return Colors.red;
    if (progress < 0.5) return Colors.orange;
    if (progress < 1.0) return Colors.yellow.shade700;
    return Colors.green;
  }

  void _showAddTaskDialog(BuildContext context, TasksBloc bloc) {
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Agregar Listado'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Nombre del listado',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                bloc.add(
                  AddTask(
                    Task(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameController.text.trim(),
                      items: const [],
                    ),
                  ),
                );
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, TasksBloc bloc, Task task) {
    final nameController = TextEditingController(text: task.name);
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar Listado'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Nombre del Listado',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                bloc.add(
                  UpdateTask(task.copyWith(name: nameController.text.trim())),
                );
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, TasksBloc bloc, Task task) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar Listado'),
        content: Text('¿Estás seguro de que deseas eliminar "${task.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              bloc.add(DeleteTask(task.id));
              Navigator.pop(dialogContext);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportTasks(BuildContext context, TasksBloc bloc) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Exportando listados...'),
                ],
              ),
            ),
          ),
        ),
      );

      // Trigger export
      bloc.add(const ExportTasks());

      // Wait for the export to complete
      await for (final state in bloc.stream) {
        if (state is TasksExported) {
          // Close loading dialog
          if (context.mounted) Navigator.pop(context);

          // Get temporary directory
          final directory = await getTemporaryDirectory();
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final file = File('${directory.path}/listados_habitos_$timestamp.txt');

          // Write to file
          await file.writeAsString(state.exportText);

          // Share the file
          final result = await Share.shareXFiles(
            [XFile(file.path)],
            subject: 'Mis Listados de Hábitos',
            text: 'Compartiendo mis listados de hábitos',
          );

          // Show success message if shared
          if (context.mounted && result.status == ShareResultStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Listados exportados exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
          }

          break;
        } else if (state is TasksError) {
          // Close loading dialog
          if (context.mounted) Navigator.pop(context);

          // Show error message
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error al exportar: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
          break;
        }
      }
    } catch (e) {
      // Close loading dialog if still open
      if (context.mounted) Navigator.pop(context);

      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Administrar Listados'),
        centerTitle: true,
        actions: [
          Builder(
            builder: (context) {
              final bloc = context.read<TasksBloc>();
              return IconButton(
                icon: const Icon(Icons.share),
                tooltip: 'Exportar Listados',
                onPressed: () => _exportTasks(context, bloc),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TasksBloc, TasksState>(
        builder: (context, state) {
          final bloc = context.read<TasksBloc>();
          
          if (state is TasksLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (state is TasksError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${state.message}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      bloc.add(const LoadTasks());
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          
          if (state is TasksLoaded) {
            final tasks = state.tasks;
            
            if (tasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No hay listados aún',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Toca el botón "+" para agregar tu primer listado',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }
            
            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final progress = task.progressPercentage;
                final progressColor = _getProgressColor(progress);
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.progressFraction,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    title: Text(
                      task.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: progressColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showEditTaskDialog(context, bloc, task),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          color: Colors.red,
                          onPressed: () => _showDeleteConfirmation(context, bloc, task),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (navContext) => BlocProvider.value(
                            value: bloc,
                            child: TaskDetailsScreen(
                              taskId: task.id,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }

          return const Center(child: Text('Estado desconocido'));
        },
      ),
      floatingActionButton: Builder(
        builder: (context) {
          final bloc = context.read<TasksBloc>();
          return FloatingActionButton.extended(
            onPressed: () => _showAddTaskDialog(context, bloc),
            icon: const Icon(Icons.add),
            label: const Text('Agregar Listado'),
          );
        },
      ),
    );
  }
}
