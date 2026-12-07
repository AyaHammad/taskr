import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:taskr/state/task_state.dart';
import 'package:taskr/widgets/empty_state.dart';
import 'package:taskr/widgets/error_state.dart';
import 'package:taskr/widgets/loading_view.dart';
import 'package:taskr/widgets/task_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();
    final state = context.read<TaskState>();
    Future.microtask(() => state.loadTasks());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TaskState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Taskr'),
        actions: [
          IconButton(
            onPressed: () {
              context.push('/add');
            },
            icon: const Icon(Icons.add),
            tooltip: 'Add Task',
          ),
        ],
      ),
      body: Column(
        children: [
          DropdownButton<TaskFilter>(
            value: state.selectedFilter,
            items: const [
              DropdownMenuItem(value: TaskFilter.all, child: Text('All')),
              DropdownMenuItem(
                value: TaskFilter.pending,
                child: Text('Pending'),
              ),
              DropdownMenuItem(value: TaskFilter.done, child: Text('Done')),
            ],
            onChanged: (filter) {
              if (filter != null) {
                context.read<TaskState>().setFilter(filter);
              }
            },
          ),

          Expanded(child: _buildBody(state)),
        ],
      ),
    );
  }

  Widget _buildBody(TaskState state) {
    if (state.status == TaskStatus.loading) {
      return const LoadingView();
    }

    if (state.status == TaskStatus.error) {
      return ErrorState(onRetry: context.read<TaskState>().retry);
    }

    if (state.filteredItems.isEmpty) {
      return const EmptyState();
    }

    return ListView.builder(
      itemCount: state.filteredItems.length,
      itemBuilder: (context, index) {
        final task = state.filteredItems[index];

        return TaskCard(
          task: task,
          onTap: () {
            context.push('/task/${task.id}');
          },
        );
      },
    );
  }
}
