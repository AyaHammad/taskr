import 'package:flutter/material.dart';
import 'package:taskr/models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const TaskCard({super.key, required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(task.title, style: textTheme.titleMedium),
        subtitle: Text(task.completed ? 'Done' : 'Pending'),
        trailing: Icon(
          task.completed ? Icons.check_circle : Icons.circle_outlined,
        ),
      ),
    );
  }
}
