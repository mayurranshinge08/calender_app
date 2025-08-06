import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class AddEditTaskScreen extends StatefulWidget {
  final DateTime selectedDate;
  final Task? task;

  const AddEditTaskScreen({super.key, required this.selectedDate, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? selectedDateTime;
  DateTime? reminderDateTime;
  String selectedPriority = 'medium';

  final List<String> priorities = ['low', 'medium', 'high'];

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description;
      selectedDateTime = widget.task!.date;
      reminderDateTime = widget.task!.reminderTime;
      selectedPriority = widget.task!.priority;
    } else {
      selectedDateTime = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
        widget.selectedDate.day,
        9, // Default to 9 AM
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime ?? widget.selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDateTime ?? DateTime.now()),
      );

      if (time != null) {
        setState(() {
          selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _selectReminderDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: reminderDateTime ?? selectedDateTime ?? widget.selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(
          reminderDateTime ?? selectedDateTime ?? DateTime.now(),
        ),
      );

      if (time != null) {
        setState(() {
          reminderDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate() && selectedDateTime != null) {
      final task = Task(
        id: widget.task?.id,
        title: _titleController.text,
        description: _descriptionController.text,
        date: selectedDateTime!,
        reminderTime: reminderDateTime,
        priority: selectedPriority,
        isCompleted: widget.task?.isCompleted ?? false,
      );

      try {
        if (widget.task == null) {
          final taskId = await DatabaseService.instance.insertTask(task);
          if (reminderDateTime != null) {
            await NotificationService.scheduleTaskReminder(
              task.copyWith(id: taskId),
            );
          }
        } else {
          await DatabaseService.instance.updateTask(task);
          if (widget.task!.reminderTime != null) {
            await NotificationService.cancelTaskReminder(widget.task!.id!);
          }
          if (reminderDateTime != null) {
            await NotificationService.scheduleTaskReminder(task);
          }
        }

        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving task: $e')));
      }
    }
  }

  Future<void> _deleteTask() async {
    if (widget.task != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text('Delete Task'),
              content: const Text('Are you sure you want to delete this task?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
      );

      if (confirmed == true) {
        await DatabaseService.instance.deleteTask(widget.task!.id!);
        if (widget.task!.reminderTime != null) {
          await NotificationService.cancelTaskReminder(widget.task!.id!);
        }
        Navigator.pop(context, true);
      }
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (widget.task != null)
            IconButton(onPressed: _deleteTask, icon: const Icon(Icons.delete)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Date & Time'),
                subtitle: Text(
                  selectedDateTime != null
                      ? '${selectedDateTime!.day}/${selectedDateTime!.month}/${selectedDateTime!.year} ${selectedDateTime!.hour.toString().padLeft(2, '0')}:${selectedDateTime!.minute.toString().padLeft(2, '0')}'
                      : 'Select date and time',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _selectDateTime,
              ),
              const Divider(),
              ListTile(
                title: const Text('Reminder'),
                subtitle: Text(
                  reminderDateTime != null
                      ? '${reminderDateTime!.day}/${reminderDateTime!.month}/${reminderDateTime!.year} ${reminderDateTime!.hour.toString().padLeft(2, '0')}:${reminderDateTime!.minute.toString().padLeft(2, '0')}'
                      : 'No reminder set',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (reminderDateTime != null)
                      IconButton(
                        onPressed:
                            () => setState(() => reminderDateTime = null),
                        icon: const Icon(Icons.clear),
                      ),
                    const Icon(Icons.notifications),
                  ],
                ),
                onTap: _selectReminderDateTime,
              ),
              const Divider(),
              ListTile(
                title: const Text('Priority'),
                trailing: DropdownButton<String>(
                  value: selectedPriority,
                  items:
                      priorities.map((priority) {
                        return DropdownMenuItem(
                          value: priority,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _getPriorityColor(priority),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(priority.toUpperCase()),
                            ],
                          ),
                        );
                      }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedPriority = value);
                    }
                  },
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveTask,
                  child: Text(widget.task == null ? 'Add Task' : 'Update Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
