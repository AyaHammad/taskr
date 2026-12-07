import 'package:go_router/go_router.dart';
import 'package:taskr/screens/add_task_screen.dart';
import 'package:taskr/screens/error_screen.dart';
import 'package:taskr/screens/task_detail_screen.dart';
import 'package:taskr/screens/task_list_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'tasks',
      builder: (context, state) => TaskListScreen(),
    ),
    GoRoute(
      path: '/task/:id',
      name: 'task-detail',
      builder: (context, state) =>
          TaskDetailScreen(taskId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/add',
      name: 'add_task',
      builder: (context, state) => AddTaskScreen(),
    ),
  ],
  errorBuilder: (context, state) => ErrorScreen(),
);
