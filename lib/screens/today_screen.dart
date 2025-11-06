import 'package:flutter/material.dart';
import '../models/chore.dart';
import '../widgets/chore_widget.dart';
import 'dashboard_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final List<Chore> chores = [
    Chore(title: 'Exercise'),
    Chore(title: 'Brush your teeth'),
    Chore(title: 'Morning routine'),
    Chore(title: 'Look at the phone just 30 mins'),
  ];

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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$completedCount/${chores.length}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                // TODO: Add new task or complete all
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Check action!')),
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
