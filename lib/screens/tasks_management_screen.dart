import 'package:flutter/material.dart';
import '../config/tasks_config.dart';
import 'task_details_screen.dart';

class TasksManagementScreen extends StatefulWidget {
  const TasksManagementScreen({super.key});

  @override
  State<TasksManagementScreen> createState() => _TasksManagementScreenState();
}

class _TasksManagementScreenState extends State<TasksManagementScreen> {
  final List<String> tasks = TasksConfig.getTaskNames();
  
  // Mock progress data - fractions for each task
  final List<String> progressFractions = ['0/3', '1/3', '2/3', '3/3'];
  
  // Calculate progress percentage (0.0 to 1.0)
  double _getProgressValue(String fraction) {
    final parts = fraction.split('/');
    if (parts.length == 2) {
      final numerator = int.tryParse(parts[0]) ?? 0;
      final denominator = int.tryParse(parts[1]) ?? 1;
      return numerator / denominator;
    }
    return 0.0;
  }
  
  // Get color based on progress (red to green)
  Color _getProgressColor(double progress) {
    if (progress == 0.0) return Colors.red;
    if (progress < 0.5) return Colors.orange;
    if (progress < 1.0) return Colors.yellow.shade700;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Manage Tasks'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final fraction = progressFractions[index];
          final progress = _getProgressValue(fraction);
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
                  fraction,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              title: Text(
                tasks[index],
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
                    onPressed: () {
                      // TODO: Edit task
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Edit "${tasks[index]}"')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    color: Colors.red,
                    onPressed: () {
                      // TODO: Delete task
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Delete "${tasks[index]}"')),
                      );
                    },
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailsScreen(
                      taskName: tasks[index],
                      progressFraction: fraction,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Add new task
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add new task')),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}
