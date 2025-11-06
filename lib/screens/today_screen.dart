import 'package:flutter/material.dart';
import '../models/chore.dart';
import '../widgets/chore_widget.dart';
import '../widgets/progress_card.dart';
import '../config/tasks_config.dart';
import 'dashboard_screen.dart';
import 'tasks_management_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final List<Chore> chores = TasksConfig.getDefaultChores();

  void _toggleChore(int index) {
    setState(() {
      chores[index].isCompleted = !chores[index].isCompleted;
    });
  }

  int get completedCount => chores.where((chore) => chore.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Today'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          ProgressCard(
            completed: completedCount,
            total: chores.length,
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: chores.length,
              itemBuilder: (context, index) {
                return ChoreWidget(
                  chore: chores[index],
                  onToggle: () => _toggleChore(index),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DashboardScreen(),
                  ),
                );
              },
              heroTag: 'dashboard',
              child: const Icon(Icons.dashboard),
            ),
            FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TasksManagementScreen(),
                  ),
                );
              },
              heroTag: 'check',
              child: const Icon(Icons.check),
            ),
          ],
        ),
      ),
    );
  }
}
