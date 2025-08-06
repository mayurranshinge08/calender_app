import 'package:flutter/material.dart';

import '../models/task.dart';

class CustomCalendar extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final Map<DateTime, List<Task>> tasksMap;

  const CustomCalendar({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    required this.tasksMap,
  });

  @override
  State<CustomCalendar> createState() => _CustomCalendarState();
}

class _CustomCalendarState extends State<CustomCalendar> {
  late DateTime currentMonth;

  @override
  void initState() {
    super.initState();
    currentMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
  }

  void _previousMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    });
  }

  List<DateTime> _getDaysInMonth() {
    final firstDay = DateTime(currentMonth.year, currentMonth.month, 1);
    final lastDay = DateTime(currentMonth.year, currentMonth.month + 1, 0);
    final startDate = firstDay.subtract(Duration(days: firstDay.weekday - 1));

    List<DateTime> days = [];
    for (int i = 0; i < 42; i++) {
      days.add(startDate.add(Duration(days: i)));
    }
    return days;
  }

  bool _isToday(DateTime date) {
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  bool _isSelected(DateTime date) {
    return date.year == widget.selectedDate.year &&
        date.month == widget.selectedDate.month &&
        date.day == widget.selectedDate.day;
  }

  bool _isCurrentMonth(DateTime date) {
    return date.month == currentMonth.month;
  }

  bool _hasTasks(DateTime date) {
    final dateKey = DateTime(date.year, date.month, date.day);
    return widget.tasksMap.containsKey(dateKey) &&
        widget.tasksMap[dateKey]!.isNotEmpty;
  }

  int _getCompletedTasksCount(DateTime date) {
    final dateKey = DateTime(date.year, date.month, date.day);
    final tasks = widget.tasksMap[dateKey] ?? [];
    return tasks.where((task) => task.isCompleted).length;
  }

  int _getTotalTasksCount(DateTime date) {
    final dateKey = DateTime(date.year, date.month, date.day);
    return widget.tasksMap[dateKey]?.length ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final days = _getDaysInMonth();
    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _previousMonth,
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${monthNames[currentMonth.month - 1]} ${currentMonth.year}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: _nextMonth,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Week day headers
          Row(
            children:
                weekDays.map((day) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  );
                }).toList(),
          ),
          const SizedBox(height: 8),
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: 42,
            itemBuilder: (context, index) {
              final date = days[index];
              final isToday = _isToday(date);
              final isSelected = _isSelected(date);
              final isCurrentMonth = _isCurrentMonth(date);
              final hasTasks = _hasTasks(date);
              final completedTasks = _getCompletedTasksCount(date);
              final totalTasks = _getTotalTasksCount(date);

              return GestureDetector(
                onTap: () => widget.onDateSelected(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color:
                        isSelected
                            ? Theme.of(context).primaryColor
                            : isToday
                            ? Theme.of(context).primaryColor.withOpacity(0.3)
                            : null,
                    borderRadius: BorderRadius.circular(8),
                    border:
                        isToday && !isSelected
                            ? Border.all(color: Theme.of(context).primaryColor)
                            : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color:
                              isSelected
                                  ? Colors.white
                                  : isCurrentMonth
                                  ? Colors.black
                                  : Colors.grey,
                          fontWeight: isToday ? FontWeight.bold : null,
                        ),
                      ),
                      if (hasTasks) ...[
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color:
                                    completedTasks == totalTasks
                                        ? Colors.green
                                        : completedTasks > 0
                                        ? Colors.orange
                                        : Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                            if (totalTasks > 1) ...[
                              const SizedBox(width: 2),
                              Text(
                                '$totalTasks',
                                style: TextStyle(
                                  fontSize: 10,
                                  color:
                                      isSelected ? Colors.white : Colors.grey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
