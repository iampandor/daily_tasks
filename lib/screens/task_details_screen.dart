import 'package:flutter/material.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskName;
  final String progressFraction;

  const TaskDetailsScreen({
    super.key,
    required this.taskName,
    required this.progressFraction,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  // Mock subtask items with completion status
  final List<Map<String, dynamic>> taskItems = [
    {'name': 'Morning warmup', 'isCompleted': false},
    {'name': 'Cardio session', 'isCompleted': true},
    {'name': 'Stretching', 'isCompleted': false},
  ];

  void _toggleCompletion(int index) {
    setState(() {
      taskItems[index]['isCompleted'] = !taskItems[index]['isCompleted'];
    });
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = taskItems.where((item) => item['isCompleted'] as bool).length;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.taskName),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Task Progress',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.taskName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$completedCount/${taskItems.length}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Task items list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: taskItems.length,
              itemBuilder: (context, index) {
                final item = taskItems[index];
                final isCompleted = item['isCompleted'] as bool;
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    leading: Checkbox(
                      value: isCompleted,
                      onChanged: (value) => _toggleCompletion(index),
                    ),
                    title: Text(
                      item['name'] as String,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: isCompleted ? Colors.grey : Colors.black,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Edit "${item['name']}"')),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20),
                          color: Colors.red,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Delete "${item['name']}"')),
                            );
                          },
                        ),
                      ],
                    ),
                    onTap: () => _toggleCompletion(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add new item')),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}
