import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/database_service.dart';
import '../widgets/custom_calender.dart';
import '../widgets/task_list.dart';
import 'add_edit_task_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selectedDate = DateTime.now();
  List<Task> tasksForSelectedDate = [];
  Map<DateTime, List<Task>> allTasks = {};

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await DatabaseService.instance.getAllTasks();
    final Map<DateTime, List<Task>> taskMap = {};

    for (final task in tasks) {
      final date = DateTime(task.date.year, task.date.month, task.date.day);
      if (taskMap[date] == null) {
        taskMap[date] = [];
      }
      taskMap[date]!.add(task);
    }

    setState(() {
      allTasks = taskMap;
      _updateTasksForSelectedDate();
    });
  }

  void _updateTasksForSelectedDate() {
    final date = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    tasksForSelectedDate = allTasks[date] ?? [];
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      selectedDate = date;
      _updateTasksForSelectedDate();
    });
  }

  Future<void> _navigateToAddTask() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTaskScreen(selectedDate: selectedDate),
      ),
    );

    if (result == true) {
      _loadTasks();
    }
  }

  Future<void> _navigateToEditTask(Task task) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                AddEditTaskScreen(selectedDate: selectedDate, task: task),
      ),
    );

    if (result == true) {
      _loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar Task Manager'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          CustomCalendar(
            selectedDate: selectedDate,
            onDateSelected: _onDateSelected,
            tasksMap: allTasks,
          ),
          const Divider(),
          Expanded(
            child: TaskList(
              tasks: tasksForSelectedDate,
              selectedDate: selectedDate,
              onTaskTap: _navigateToEditTask,
              onTaskUpdated: _loadTasks,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
