import 'package:flutter/material.dart';
import '../models/chore.dart';

class ChoreWidget extends StatelessWidget {
  final Chore chore;
  final VoidCallback onToggle;

  const ChoreWidget({
    super.key,
    required this.chore,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ),
        leading: Checkbox(
          value: chore.isCompleted,
          onChanged: (value) => onToggle(),
        ),
        title: Text(
          chore.title,
          style: TextStyle(
            fontSize: 16,
            decoration: chore.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: chore.isCompleted ? Colors.grey : Colors.black,
          ),
        ),
        onTap: onToggle,
      ),
    );
  }
}
