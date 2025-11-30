import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../model/task.dart';
import '../repository/task_repository.dart';

enum Filter { all, done, pending }

class TaskCubit extends Cubit<List<Task>> {
  final TaskRepository repository;
  Filter currentFilter = Filter.all;

  TaskCubit(this.repository) : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    final tasks = await repository.loadTasks();
    emit(tasks);
  }

  Future<void> _save() async {
    await repository.saveTasks(state);
  }

  void addTask(String title, String category, DateTime? dueDate) {
    final newTask = Task(
      id: const Uuid().v4(),
      title: title,
      category: category,
      dueDate: dueDate,
    );

    final updated = [...state, newTask];
    emit(updated);
    _save();
  }

  void toggleTask(String id) {
    final updated = state.map((task) {
      if (task.id == id) {
        return task.copyWith(isDone: !task.isDone);
      }
      return task;
    }).toList();

    emit(updated);
    _save();
  }

  void editTask(String id, String newTitle, String newCategory) {
    final updated = state.map((task) {
      if (task.id == id) {
        return task.copyWith(
          title: newTitle,
          category: newCategory,
        );
      }
      return task;
    }).toList();

    emit(updated);
    _save();
  }

  void deleteTask(String id) {
    final updated = state.where((task) => task.id != id).toList();
    emit(updated);
    _save();
  }

  List<Task> get filteredTasks {
    switch (currentFilter) {
      case Filter.done:
        return state.where((task) => task.isDone).toList();
      case Filter.pending:
        return state.where((task) => !task.isDone).toList();
      case Filter.all:
      default:
        return state;
    }
  }

  void setFilter(Filter filter) {
    currentFilter = filter;
    emit([...state]);
  }

  int get remainingTasks =>
      state.where((task) => !task.isDone).length;
}
