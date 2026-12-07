import 'package:flutter/material.dart';
import 'package:taskr/models/task.dart';
import 'package:taskr/services/task_repository.dart';

enum TaskStatus { idle, loading, ready, error }

enum TaskFilter { all, pending, done }

class TaskState extends ChangeNotifier {
  final TaskRepository repository;

  TaskState(this.repository);
  List<Task> items = [];

  TaskStatus _status = TaskStatus.idle;

  TaskStatus get status => _status;

  Future<void> loadTasks() async {
    _status = TaskStatus.loading;
    notifyListeners();

    try {
      items = await repository.fetchTasks();
      _status = TaskStatus.ready;
    } catch (e) {
      _status = TaskStatus.error;
    }

    notifyListeners();
  }

  Future<void> addTask(String title, {bool completed = false}) async {
    try {
      await repository.createTask(title, completed: completed);
      await loadTasks();
    } catch (e) {
      _status = TaskStatus.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> retry() async {
    await loadTasks();
  }

  TaskFilter _selectedFilter = TaskFilter.all;

  TaskFilter get selectedFilter => _selectedFilter;

  void setFilter(TaskFilter filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  List<Task> get filteredItems {
    switch (_selectedFilter) {
      case TaskFilter.pending:
        return items.pending;

      case TaskFilter.done:
        return items.done;

      case TaskFilter.all:
        return items;
    }
  }
}
