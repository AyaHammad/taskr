import 'package:dio/dio.dart';
import 'package:taskr/models/task.dart';
import 'package:taskr/models/user.dart';
import 'package:taskr/storage/task_cache.dart';

class TaskRepository {
  final Dio dio;
  final TaskCache cache;
  TaskRepository(this.dio, this.cache);

  Future<List<Task>> fetchTasks() async {
    try {
      final response = await dio.get('/todos');

      final tasks = (response.data as List)
          .map((json) => Task.fromJson(json))
          .toList();

      await cache.saveTasks(tasks.map((task) => task.toJson()).toList());

      return tasks;
    } catch (e) {
      final cachedTasks = cache.getTasks();

      if (cachedTasks.isNotEmpty) {
        return cachedTasks.map((json) => Task.fromJson(json)).toList();
      }

      rethrow;
    }
  }

  Future<Task> fetchTask(int id) async {
    final response = await dio.get('/todos/$id');
    return Task.fromJson(response.data);
  }

  Future<User> fetchUser(int userId) async {
    final response = await dio.get('/users/$userId');
    return User.fromJson(response.data);
  }

  Future<Task> createTask(String title, {bool completed = false}) async {
    final respone = await dio.post(
      '/todos',
      data: {'userId': 1, 'title': title, 'completed': completed},
    );
    return Task.fromJson(respone.data);
  }
}
