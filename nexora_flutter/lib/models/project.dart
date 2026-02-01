class Project {
  String name;
  String description;
  String status; // 'active', 'completed', 'in-progress'
  String? startDate;
  String? targetDate;
  String? githubUrl;

  Project({
    required this.name,
    required this.description,
    this.status = 'active',
    this.startDate,
    this.targetDate,
    this.githubUrl,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'status': status,
    'startDate': startDate,
    'targetDate': targetDate,
    'githubUrl': githubUrl,
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    name: json['name'],
    description: json['description'],
    status: json['status'] ?? 'active',
    startDate: json['startDate'],
    targetDate: json['targetDate'],
    githubUrl: json['githubUrl'],
  );
}
