import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taskr/models/task.dart';
import 'package:taskr/services/task_repository.dart';
import 'package:taskr/state/task_state.dart';
import 'package:taskr/storage/task_cache.dart';

class FakeTaskRepository extends TaskRepository {
  final List<Task> fakeTasks = [];
  bool shouldFail = false;

  FakeTaskRepository(super.dio, super.cache);

  @override
  Future<List<Task>> fetchTasks() async {
    if (shouldFail) {
      throw Exception('Fake error');
    }

    return fakeTasks;
  }

  @override
  Future<Task> createTask(String title, {bool completed = false}) async {
    if (shouldFail) {
      throw Exception('Fake error');
    }

    final task = Task(
      id: fakeTasks.length + 1,
      userId: 1,
      title: title,
      completed: completed,
    );

    fakeTasks.add(task);

    return task;
  }
}

void main() {
  test('loading → items', () async {
    final repository = FakeTaskRepository(Dio(), TaskCache());

    repository.fakeTasks.add(
      Task(id: 1, userId: 1, title: 'Test task', completed: false),
    );

    final state = TaskState(repository);

    final future = state.loadTasks();

    expect(state.status, TaskStatus.loading);

    await future;

    expect(state.status, TaskStatus.ready);
    expect(state.items.length, 1);
    expect(state.items.first.title, 'Test task');
  });

  test('error → retry() recovers', () async {
    final repository = FakeTaskRepository(Dio(), TaskCache());
    final state = TaskState(repository);

    repository.shouldFail = true;

    await state.loadTasks();

    expect(state.status, TaskStatus.error);

    repository.shouldFail = false;

    repository.fakeTasks.add(
      Task(id: 1, userId: 1, title: 'Recovered task', completed: false),
    );

    await state.retry();

    expect(state.status, TaskStatus.ready);
    expect(state.items.length, 1);
    expect(state.items.first.title, 'Recovered task');
  });

  test('addTask updates the list', () async {
    final repository = FakeTaskRepository(Dio(), TaskCache());
    final state = TaskState(repository);

    await state.addTask('New task');

    expect(state.status, TaskStatus.ready);
    expect(state.items.length, 1);
    expect(state.items.first.title, 'New task');
  });
}
