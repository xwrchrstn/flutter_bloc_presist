import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/task_cubit.dart';
import 'repository/task_repository.dart';
import 'ui/task_page.dart';

void main() {
  final repository = TaskRepository();

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final TaskRepository repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TaskCubit(repository),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Smart Task App',
        theme: ThemeData(primarySwatch: Colors.indigo),
        home: const TaskPage(),
      ),
    );
  }
}
