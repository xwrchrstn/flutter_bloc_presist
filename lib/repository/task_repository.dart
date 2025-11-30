import 'package:shared_preferences/shared_preferences.dart';
import '../model/task.dart';

class TaskRepository {
  static const String _key = "tasks";

  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map((e) => Task.fromJson(e)).toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final list = tasks.map((e) => e.toJson()).toList();
    await prefs.setStringList(_key, list);
  }
}
