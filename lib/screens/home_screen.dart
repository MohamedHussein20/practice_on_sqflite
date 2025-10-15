import 'package:database/database/database_helper.dart';
import 'package:database/models/task_model.dart';
import 'package:database/widgets/add_task_bottom_sheet.dart';
import 'package:database/widgets/todo_item.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final dbHelper = TaskDatabaseHelper();
  late Future<List<TaskModel>> tasksFuture;

  @override
  void initState() {
    super.initState();
    tasksFuture = dbHelper.getAllTasks();
  }

  void refreshTasks() {
    setState(() {
      tasksFuture = dbHelper.getAllTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showModalBottomSheet(
            isScrollControlled: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            context: context,
            builder: (context) => const AddTaskBottomSheet(),
          );

          refreshTasks();
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FutureBuilder<List<TaskModel>>(
            future: tasksFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("No tasks yet!"));
              }

              final tasks = snapshot.data!;
              return ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return TodoItem(
                    task: task,
                    onDelete: refreshTasks, 
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
