import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskr/router/app_router.dart';
import 'package:taskr/storage/task_cache.dart';
import 'package:taskr/services/api_client.dart';
import 'package:taskr/services/task_repository.dart';
import 'package:taskr/state/task_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cache = TaskCache();
  await cache.init();
  final apiClient = ApiClient();
  final repository = TaskRepository(apiClient.dio, cache);

  runApp(
    Provider<TaskRepository>(
      create: (_) => repository,
      child: ChangeNotifierProvider(
        create: (_) => TaskState(repository),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Taskr',
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
