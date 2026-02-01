class Todo {
  final int id;
  String text;
  bool completed;
  String priority; // 'low', 'medium', 'high'
  bool reminder;
  String? time; // ISO string
  String? deadline; // ISO string for deadline date
  String? completedAt; // ISO string for completion date

  Todo({
    required this.id,
    required this.text,
    this.completed = false,
    this.priority = 'medium',
    this.reminder = false,
    this.time,
    this.deadline,
    this.completedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'completed': completed,
    'priority': priority,
    'reminder': reminder,
    'time': time,
    'deadline': deadline,
    'completedAt': completedAt,
  };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'],
    text: json['text'],
    completed: json['completed'] ?? false,
    priority: json['priority'] ?? 'medium',
    reminder: json['reminder'] ?? false,
    time: json['time'],
    deadline: json['deadline'],
    completedAt: json['completedAt'],
  );
}
