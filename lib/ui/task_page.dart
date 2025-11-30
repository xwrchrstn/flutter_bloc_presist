import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/task_cubit.dart';
import '../model/task.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  DateTime? _selectedDate;

  void _addTask() {
    if (_titleController.text.isEmpty ||
        _categoryController.text.isEmpty) {
      return;
    }

    context.read<TaskCubit>().addTask(
          _titleController.text,
          _categoryController.text,
          _selectedDate,
        );

    _titleController.clear();
    _categoryController.clear();
    setState(() => _selectedDate = null);
  }

  void _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );

    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TaskCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Task Manager"),
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              cubit.setFilter(value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                  value: Filter.all, child: Text("All")),
              PopupMenuItem(
                  value: Filter.done, child: Text("Done")),
              PopupMenuItem(
                  value: Filter.pending,
                  child: Text("Pending")),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey[200],
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration:
                      const InputDecoration(labelText: "Task"),
                ),
                const SizedBox(height: 5),
                TextField(
                  controller: _categoryController,
                  decoration:
                      const InputDecoration(labelText: "Category"),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(_selectedDate == null
                        ? "No due date"
                        : DateFormat.yMMMd()
                            .format(_selectedDate!)),
                    const Spacer(),
                    TextButton(
                      onPressed: _pickDate,
                      child: const Text("Pick Date"),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add),
                  label: const Text("Add Task"),
                )
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Remaining tasks: ${cubit.remainingTasks}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: cubit.filteredTasks.length,
              itemBuilder: (context, index) {
                final Task task = cubit.filteredTasks[index];

                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: task.isDone,
                      onChanged: (_) => cubit.toggleTask(task.id),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      "${task.category} - ${task.dueDate != null ? DateFormat.yMMMd().format(task.dueDate!) : "No due date"}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () =>
                          cubit.deleteTask(task.id),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
