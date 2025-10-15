import 'package:database/database/database_helper.dart';
import 'package:database/models/task_model.dart';
import 'package:database/widgets/add_task_button.dart';
import 'package:database/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';


class AddTaskForm extends StatefulWidget {
  const AddTaskForm({super.key});

  @override
  State<AddTaskForm> createState() => _AddTaskFormState();
}

class _AddTaskFormState extends State<AddTaskForm> {
  final GlobalKey<FormState> formKey = GlobalKey();
  AutovalidateMode autoValidateMode = AutovalidateMode.disabled;
  String? title;
  String? description;

  final dbHelper = TaskDatabaseHelper();
  late Future<List<TaskModel>> tasksFuture;

  @override
  void initState() {
    super.initState();
    tasksFuture = dbHelper.getAllTasks();
  }

  /// Reload data after adding a new task
  void refreshTasks() {
    setState(() {
      tasksFuture = dbHelper.getAllTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Form(
            key: formKey,
            autovalidateMode: autoValidateMode,
            child: Column(
              children: [
                CustomTextField(
                  hintText: 'Title',
                  onSaved: (value) => title = value,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  hintText: 'Description',
                  maxLines: 5,
                  onSaved: (value) => description = value,
                ),
                const SizedBox(height: 16),
                AddTaskButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();

                      final currentDate = DateTime.now();
                      final formattedDate = DateFormat.yMd().format(
                        currentDate,
                      );

                      final task = TaskModel(
                        id: const Uuid().v4(), 
                        title: title!,
                        description: description!,
                        date: formattedDate,
                      );

                      await dbHelper.insertTask(task);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Task added successfully!'),
                        ),
                      );

                      formKey.currentState!.reset();
                      Navigator.of(context).pop();
                      refreshTasks();
                    } else {
                      setState(() {
                        autoValidateMode = AutovalidateMode.always;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
