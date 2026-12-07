import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:taskr/models/task.dart';
import 'package:taskr/services/task_repository.dart';
import 'package:taskr/state/task_state.dart';
import 'package:taskr/storage/task_cache.dart';
import 'package:taskr/screens/task_list_screen.dart';
import 'package:taskr/screens/task_detail_screen.dart';

class FakeTaskRepository extends TaskRepository {
  FakeTaskRepository(super.dio, super.cache);

  @override
  Future<List<Task>> fetchTasks() async {
    return [Task(id: 1, userId: 1, title: 'Test task', completed: false)];
  }

  @override
  Future<Task> createTask(String title, {bool completed = false}) async {
    return Task(id: 1, userId: 1, title: title, completed: completed);
  }
}

void main() {
  testWidgets('task list renders tasks', (tester) async {
    final repository = FakeTaskRepository(Dio(), TaskCache());

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
        GoRoute(
          path: '/task/:id',
          builder: (context, state) =>
              TaskDetailScreen(taskId: state.pathParameters['id']!),
        ),
      ],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TaskState(repository),
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Test task'), findsOneWidget);
  });
}
