import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../models/user.dart';
import '../services/task_repository.dart';
import '../widgets/error_state.dart';
import '../widgets/loading_view.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  Task? task;
  User? user;

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final repository = context.read<TaskRepository>();

      final fetchedTask = await repository.fetchTask(int.parse(widget.taskId));

      final fetchedUser = await repository.fetchUser(fetchedTask.userId);

      if (!mounted) return;

      setState(() {
        task = fetchedTask;
        user = fetchedUser;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = 'Failed to load task';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: LoadingView());
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Details')),
        body: ErrorState(onRetry: loadDetails),
      );
    }

    final currentTask = task!;
    final currentUser = user!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Task',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Text(currentTask.title, style: textTheme.headlineSmall),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: currentTask.completed
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context).colorScheme.secondaryContainer,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    currentTask.completed
                        ? Icons.check_circle
                        : Icons.pending_actions,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    currentTask.completed ? 'Completed' : 'Pending',
                    style: textTheme.labelLarge,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            Text(
              'Task Owner',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Text(
                          currentUser.name.isNotEmpty
                              ? currentUser.name[0].toUpperCase()
                              : '?',
                        ),
                      ),
                      title: Text(
                        currentUser.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: currentUser.username != null
                          ? Text('@${currentUser.username}')
                          : null,
                    ),

                    const Divider(),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.email_outlined),
                      title: Text(currentUser.email),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
