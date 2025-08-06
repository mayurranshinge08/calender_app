class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime date;
  final DateTime? reminderTime;
  final bool isCompleted;
  final String priority; // 'low', 'medium', 'high'

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    this.reminderTime,
    this.isCompleted = false,
    this.priority = 'medium',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.millisecondsSinceEpoch,
      'reminderTime': reminderTime?.millisecondsSinceEpoch,
      'isCompleted': isCompleted ? 1 : 0,
      'priority': priority,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      reminderTime:
          map['reminderTime'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['reminderTime'])
              : null,
      isCompleted: map['isCompleted'] == 1,
      priority: map['priority'] ?? 'medium',
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? date,
    DateTime? reminderTime,
    bool? isCompleted,
    String? priority,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      reminderTime: reminderTime ?? this.reminderTime,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
    );
  }
}
