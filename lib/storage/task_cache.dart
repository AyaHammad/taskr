import 'package:hive_flutter/hive_flutter.dart';

class TaskCache {
  static const String boxName = 'task_cache';
  static const String tasksKey = 'tasks';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }

  Future<void> saveTasks(List<Map<String, dynamic>> tasks) async {
    final box = Hive.box(boxName);
    await box.put(tasksKey, tasks);
  }

  List<Map<String, dynamic>> getTasks() {
    final box = Hive.box(boxName);

    final data = box.get(tasksKey);

    if (data == null) {
      return [];
    }

    return List<Map<String, dynamic>>.from(
      (data as List).map(
        (item) => Map<String, dynamic>.from(item),
      ),
    );
  }
}