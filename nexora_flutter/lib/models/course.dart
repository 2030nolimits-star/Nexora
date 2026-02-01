class Course {
  String name;
  String where; // Platform/Location
  String description;
  int completed;
  int target; // Target lessons
  String? startDate;
  String? targetDate;

  Course({
    required this.name,
    this.where = '',
    this.description = '',
    this.completed = 0,
    required this.target,
    this.startDate,
    this.targetDate,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'where': where,
    'description': description,
    'completed': completed,
    'target': target,
    'startDate': startDate,
    'targetDate': targetDate,
  };

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    name: json['name'],
    where: json['where'] ?? '',
    description: json['description'] ?? '',
    completed: json['completed'] ?? 0,
    target: json['target'] ?? 10,
    startDate: json['startDate'],
    targetDate: json['targetDate'],
  );
}
